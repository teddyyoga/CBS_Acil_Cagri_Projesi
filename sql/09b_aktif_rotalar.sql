-- Ankara, eğitim simülasyonu. Dosyanın tamamını tek seferde çalıştırın.
-- Güncel araç noktasından olay noktasına. Kapanma, dönüş kısıtları ve
-- anlık trafik henüz hesaba katılmaz. Kalıcı tablolara yazılmaz.
BEGIN;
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
WHERE g.durum='aktif' AND o.bolge_id=1;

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
       a.metre*(bitis-f) AS metre,
       ST_LineSubstring(a.geom,f,bitis) AS geom
FROM k JOIN ag09 a USING(id) WHERE bitis>f;

CREATE TEMP TABLE cift09 ON COMMIT DROP AS
SELECT gid,olay_id,ambulans_kodu,
       max(v) FILTER (WHERE tip='A') AS source,max(v) FILTER (WHERE tip='O') AS target
FROM nokta09 LEFT JOIN bol09 USING(id,f) GROUP BY gid,olay_id,ambulans_kodu;

-- pgAdmin'de son komut sonuç satırlarını döndürsün.
DROP TABLE IF EXISTS pg_temp.aktif_rota_sonuc09b;
CREATE TEMP TABLE aktif_rota_sonuc09b ON COMMIT PRESERVE ROWS AS
WITH adim AS (
    SELECT r.start_vid,r.end_vid,r.path_seq,r.cost,k.metre,
           CASE WHEN r.node=k.source THEN k.geom ELSE ST_Reverse(k.geom) END AS parca
    FROM pgr_dijkstra(
        'SELECT id,source,target,cost,reverse_cost FROM pg_temp.kenar09',
        'SELECT DISTINCT source,target FROM pg_temp.cift09 WHERE source<>target',true
    ) r JOIN kenar09 k ON k.id=r.edge
), rota AS (
    SELECT start_vid,end_vid,sum(metre) AS m,sum(cost) AS sn,
           ST_MakeLine(parca ORDER BY path_seq) AS geom
    FROM adim GROUP BY start_vid,end_vid
)
SELECT gid AS gorev,ambulans_kodu,olay_id,
       CASE WHEN source IS NULL OR target IS NULL THEN 'nokta_ag_disinda'
            WHEN source=target THEN 'ayni_nokta'
            WHEN m IS NULL THEN 'rota_yok' ELSE 'rota_var' END AS sonuc,
       round((CASE WHEN source=target THEN 0 ELSE m/1000 END)::numeric,3) AS km,
       round((CASE WHEN source=target THEN 0 ELSE sn/60 END)::numeric,2) AS tahmini_dk,
       geom AS rota_geometrisi
FROM cift09 LEFT JOIN rota ON source=start_vid AND target=end_vid
ORDER BY gid;
COMMIT;

SELECT * FROM pg_temp.aktif_rota_sonuc09b ORDER BY gorev;
