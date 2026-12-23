-- Ankara aktif görevleri. Kapanmalar, trafik ve dönüş yasakları henüz uygulanmaz.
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
       a.kesim_id,a.parca_no,a.metre*(bitis-f) AS metre,
       ST_LineSubstring(a.geom,f,bitis) AS geom
FROM k JOIN ag09 a USING(id) WHERE bitis>f;

CREATE TEMP TABLE cift09 ON COMMIT DROP AS
SELECT gid,olay_id,ambulans_kodu,
       max(v) FILTER (WHERE tip='A') AS source,max(v) FILTER (WHERE tip='O') AS target
FROM nokta09 LEFT JOIN bol09 USING(id,f) GROUP BY gid,olay_id,ambulans_kodu;


CREATE TABLE IF NOT EXISTS public.aday_rota (
    rota_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    gorevlendirme_id bigint NOT NULL REFERENCES public.gorevlendirme(gorevlendirme_id),
    alternatif_no integer NOT NULL CHECK (alternatif_no>0),
    uzunluk_m double precision NOT NULL CHECK (uzunluk_m>0),
    tahmini_sn double precision NOT NULL CHECK (tahmini_sn>0),
    geometri geometry(LineString,4326) NOT NULL,
    UNIQUE (gorevlendirme_id,alternatif_no)
);
CREATE TABLE IF NOT EXISTS public.rota_kesimi (
    rota_kesim_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rota_id bigint NOT NULL REFERENCES public.aday_rota(rota_id),
    kesim_id bigint NOT NULL REFERENCES public.yol_kesimi(kesim_id),
    parca_no integer NOT NULL,
    sira_no integer NOT NULL CHECK (sira_no>0),
    gecis_yonu text NOT NULL CHECK (gecis_yonu IN ('ileri','geri')),
    uzunluk_m double precision NOT NULL CHECK (uzunluk_m>0),
    tahmini_sn double precision NOT NULL CHECK (tahmini_sn>0),
    geometri geometry(LineString,4326) NOT NULL,
    UNIQUE (rota_id,sira_no)
);
CREATE INDEX IF NOT EXISTS aday_rota_gist ON public.aday_rota USING gist(geometri);
CREATE INDEX IF NOT EXISTS rota_kesim_yol ON public.rota_kesimi(kesim_id);
-- Daha önce kaydedilmiş görevlerin rota geçmişine dokunma.
CREATE TEMP TABLE adim09 ON COMMIT DROP AS
SELECT c.gid,r.path_id AS no,r.path_seq AS sira,k.kesim_id,k.parca_no,k.metre,r.cost,
       CASE WHEN r.node=k.source THEN 'ileri' ELSE 'geri' END AS yon,
       CASE WHEN r.node=k.source THEN k.geom ELSE ST_Reverse(k.geom) END AS parca
FROM (SELECT * FROM cift09 x WHERE x.source<>x.target AND NOT EXISTS
      (SELECT FROM public.aday_rota a WHERE a.gorevlendirme_id=x.gid)) c
CROSS JOIN LATERAL pgr_KSP(
  'SELECT id,source,target,cost,reverse_cost FROM pg_temp.kenar09',
  c.source,c.target,2, directed := true
) r JOIN kenar09 k ON k.id=r.edge;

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

CREATE OR REPLACE VIEW public.ankara_aktif_rotalar AS
SELECT r.rota_id,r.gorevlendirme_id AS gorev,a.ambulans_kodu,g.olay_id,r.alternatif_no,
 round((r.uzunluk_m/1000)::numeric,3) AS km,round((r.tahmini_sn/60)::numeric,2) AS tahmini_dk,r.geometri
FROM public.aday_rota r JOIN public.gorevlendirme g USING(gorevlendirme_id)
JOIN public.ambulans a USING(ambulans_id) JOIN public.olay o USING(olay_id)
WHERE g.durum='aktif' AND o.bolge_id=1 AND a.bolge_id=1;
COMMIT;

SELECT g.gorevlendirme_id AS gorev,a.ambulans_kodu,count(r.rota_id) AS rota_sayisi,
 max(r.km) FILTER(WHERE alternatif_no=1) AS ilk_km,
 max(r.tahmini_dk) FILTER(WHERE alternatif_no=1) AS ilk_dk,
 max(r.km) FILTER(WHERE alternatif_no=2) AS ikinci_km,
 max(r.tahmini_dk) FILTER(WHERE alternatif_no=2) AS ikinci_dk,
 (SELECT count(*) FROM public.rota_kesimi k JOIN public.aday_rota ar USING(rota_id)
  WHERE ar.gorevlendirme_id=g.gorevlendirme_id) AS adim_sayisi
FROM public.gorevlendirme g JOIN public.ambulans a USING(ambulans_id)
JOIN public.olay o USING(olay_id)
LEFT JOIN public.ankara_aktif_rotalar r ON r.gorev=g.gorevlendirme_id
WHERE g.durum='aktif' AND o.bolge_id=1
GROUP BY g.gorevlendirme_id,a.ambulans_kodu ORDER BY 1;
