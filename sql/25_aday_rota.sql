-- Eğitim senaryosu. Tamamlanan görevler için bugünkü simülasyon konumundan
-- yeniden hesaplanan adaylar. Geçmişte izlenen güzergâh veya varış ölçümü değildir.
-- 09c ile aynı yön ve hız modeli. Kapanma, trafik ve dönüş yasağı uygulanmaz.
BEGIN;
LOCK TABLE public.aday_rota IN SHARE ROW EXCLUSIVE MODE;
CREATE TEMP TABLE ag09 ON COMMIT DROP AS SELECT * FROM public.ankara_rota_agi;
CREATE INDEX ON ag09 USING gist(geom);
ANALYZE ag09;

-- 06-08 senaryosunda noktalar yol çizgilerinde üretilmişti.
-- Sadece sayısal yuvarlama payı (1 cm) kabul edilir.
CREATE TEMP TABLE nokta09 ON COMMIT DROP AS
SELECT g.gorevlendirme_id AS gid, g.olay_id, a.ambulans_kodu, p.tip,
       e.id, CASE WHEN ST_Equals(p.pt,ST_StartPoint(e.geom)) THEN 0::float8
                  WHEN ST_Equals(p.pt,ST_EndPoint(e.geom)) THEN 1::float8
                  ELSE ST_LineLocatePoint(e.geom,p.pt) END AS f
FROM public.gorevlendirme g
JOIN public.olay o USING(olay_id)
JOIN public.ambulans a ON a.ambulans_id=g.ambulans_id AND a.bolge_id=o.bolge_id
CROSS JOIN LATERAL (VALUES ('A',a.mevcut_konum),('O',o.dogrulanan_konum)) p(tip,pt)
LEFT JOIN LATERAL (
    SELECT id,geom FROM ag09
    WHERE geom && ST_Expand(p.pt,0.000001)
      AND ST_DWithin(ST_ClosestPoint(geom,p.pt)::geography,p.pt::geography,0.01)
    ORDER BY ST_Distance(geom,p.pt),id LIMIT 1
) e ON true
WHERE g.durum='tamamlandi' AND o.bolge_id=1
  AND NOT EXISTS (SELECT FROM public.aday_rota r WHERE r.gorevlendirme_id=g.gorevlendirme_id);

-- Araç ve olayın bulunduğu kenarı yerinde böl. En yakın kavşağa atlama.
CREATE TEMP TABLE bol09 ON COMMIT DROP AS
WITH ic AS (
    SELECT DISTINCT id,f FROM nokta09 WHERE f>0 AND f<1
)
SELECT id,0::float8 AS f,source AS v FROM ag09
UNION ALL SELECT id,1::float8,target FROM ag09
UNION ALL SELECT id,f,
  (SELECT max(greatest(source,target)) FROM ag09)+row_number() OVER (ORDER BY id,f) FROM ic;

CREATE TEMP TABLE kenar09 ON COMMIT DROP AS
WITH k AS (
    SELECT *,lead(f) OVER w AS bitis,lead(v) OVER w AS hedef
    FROM bol09 WINDOW w AS (PARTITION BY id ORDER BY f)
)
SELECT row_number() OVER (ORDER BY k.id,k.f) AS id,k.v AS source,k.hedef AS target,
       a.cost*(bitis-f) AS cost,a.reverse_cost*(bitis-f) AS reverse_cost,
       a.kesim_id,a.parca_no,a.metre*(bitis-f) AS metre,
       ST_LineSubstring(a.geom,f,bitis) AS geom
FROM k JOIN ag09 a USING(id) WHERE bitis>f;

CREATE TEMP TABLE cift09 ON COMMIT DROP AS
SELECT gid,olay_id,ambulans_kodu,
       max(v) FILTER (WHERE tip='A') AS source,max(v) FILTER (WHERE tip='O') AS target
FROM nokta09 LEFT JOIN bol09 USING(id,f) GROUP BY gid,olay_id,ambulans_kodu;



CREATE TEMP TABLE adim09 ON COMMIT DROP AS
WITH yollar AS MATERIALIZED (
 SELECT r.start_vid,r.end_vid,r.path_seq AS sira,k.kesim_id,k.parca_no,k.metre,r.cost,
        CASE WHEN r.node=k.source THEN 'ileri' ELSE 'geri' END AS yon,
        CASE WHEN r.node=k.source THEN k.geom ELSE ST_Reverse(k.geom) END AS parca
 FROM pgr_dijkstra(
    'SELECT id,source,target,cost,reverse_cost FROM pg_temp.kenar09',
    'SELECT DISTINCT source,target FROM pg_temp.cift09 WHERE source<>target',true
 ) r JOIN kenar09 k ON k.id=r.edge
), secim AS (
 SELECT c.* FROM cift09 c JOIN (SELECT DISTINCT start_vid,end_vid FROM yollar) y
 ON y.start_vid=c.source AND y.end_vid=c.target
 ORDER BY md5(c.gid::text),c.gid
 LIMIT (SELECT greatest(200-count(*),0) FROM public.aday_rota)
)
SELECT c.gid,1 AS no,y.* FROM secim c JOIN yollar y
 ON y.start_vid=c.source AND y.end_vid=c.target;

DO $$
BEGIN
 IF (SELECT count(*) FROM public.aday_rota)+(SELECT count(DISTINCT gid) FROM adim09)<200
 THEN RAISE EXCEPTION 'Yeterli bağlantılı görev yok. Yeni rota eklenmedi.'; END IF;
 IF EXISTS (SELECT FROM adim09 WHERE metre<=0 OR cost<=0 OR ST_IsEmpty(parca))
 THEN RAISE EXCEPTION 'Geçersiz adım'; END IF;
END $$;
DO $$
BEGIN
 IF EXISTS (SELECT FROM (
    SELECT parca,lag(parca) OVER(PARTITION BY gid,no ORDER BY sira) AS onceki FROM adim09
 ) x WHERE NOT ST_Equals(ST_EndPoint(onceki),ST_StartPoint(parca)))
 THEN RAISE EXCEPTION 'Kopuk rota adımı bulundu'; END IF;
END $$;
WITH yeni AS (
 INSERT INTO public.aday_rota(gorevlendirme_id,alternatif_no,uzunluk_m,tahmini_sn,geometri)
 SELECT gid,no,sum(metre),sum(cost),ST_MakeLine(parca ORDER BY sira)
 FROM adim09 GROUP BY gid,no
 RETURNING rota_id,gorevlendirme_id,alternatif_no
)
INSERT INTO public.rota_kesimi(rota_id,kesim_id,parca_no,sira_no,gecis_yonu,uzunluk_m,tahmini_sn,geometri)
SELECT y.rota_id,d.kesim_id,d.parca_no,d.sira,d.yon,d.metre,d.cost,d.parca
FROM adim09 d JOIN yeni y ON y.gorevlendirme_id=d.gid AND y.alternatif_no=d.no;


COMMIT;
WITH detay AS (
 SELECT rota_id,count(*) AS n,max(sira_no) AS son,sum(uzunluk_m) AS m,sum(tahmini_sn) AS sn
 FROM public.rota_kesimi GROUP BY rota_id
)
SELECT count(*) AS toplam_rota,count(*) FILTER (WHERE g.durum='aktif') AS aktif_gorev_rotasi,
 count(*) FILTER (WHERE g.durum='tamamlandi') AS tamamlanan_gorev_simulasyonu,
 sum(d.n) AS toplam_adim,
 count(*) FILTER (WHERE d.n IS NULL OR d.n<>d.son OR abs(d.m-r.uzunluk_m)>0.01
 OR abs(d.sn-r.tahmini_sn)>0.01) AS tutarsiz_rota
FROM public.aday_rota r JOIN public.gorevlendirme g USING(gorevlendirme_id)
LEFT JOIN detay d USING(rota_id);
