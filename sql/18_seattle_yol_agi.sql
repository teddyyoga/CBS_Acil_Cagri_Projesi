-- Seattle pilotu. Kaynak çizgiler değişmez. Düğüm ve kenar numaraları
-- ağ değişince yenilenebilir. Kalıcı rota için kesim_id ve parca_no saklanır.
-- Maliyetler simülasyon saniyesidir. Yalnızca ortak köşe noktaları bağlanır.
BEGIN;
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM public.yol_kesimi y JOIN public.bolge b USING(bolge_id)
                   WHERE b.ulke_kodu='US' AND b.sehir='Seattle') THEN
        RAISE EXCEPTION 'Önce 17_seattle_yol_kesimi.sql dosyasını çalıştırın.';
    END IF;
END $$;
CREATE OR REPLACE VIEW public.seattle_rota_agi AS
WITH parca AS (
    SELECT y.kesim_id, d.path[1] AS parca_no, y.yon,
           y.simulasyon_hizi, d.geom::geometry(LineString,4326) AS geom,
           ST_AsEWKB(ST_StartPoint(d.geom)) AS ilk,
           ST_AsEWKB(ST_EndPoint(d.geom)) AS son
    FROM public.yol_kesimi y
    CROSS JOIN LATERAL ST_DumpSegments(y.geometri) AS d
    WHERE y.bolge_id=(SELECT bolge_id FROM public.bolge WHERE ulke_kodu='US' AND sehir='Seattle')
      AND NOT ST_Equals(ST_StartPoint(d.geom), ST_EndPoint(d.geom))
), dugum AS (
    SELECT nokta, row_number() OVER (ORDER BY nokta) AS no
    FROM (SELECT ilk AS nokta FROM parca UNION SELECT son FROM parca) p
), ag AS (
    SELECT p.*, a.no AS source, b.no AS target,
           ST_Length(p.geom::geography) AS metre
    FROM parca p JOIN dugum a ON a.nokta=p.ilk JOIN dugum b ON b.nokta=p.son
)
SELECT row_number() OVER (ORDER BY kesim_id,parca_no) AS id,
       kesim_id, parca_no, source, target, yon, metre,
       CASE WHEN yon IN ('F','B') THEN metre*3.6/simulasyon_hizi ELSE -1 END AS cost,
       CASE WHEN yon IN ('T','B') THEN metre*3.6/simulasyon_hizi ELSE -1 END AS reverse_cost,
       geom
FROM ag;
COMMIT;

-- Bu iki bağlantı testi aynı düğüm kümesini farklı biçimde değerlendirir.
-- Tek yönler dahil edildiğinde karşılıklı erişim daha sınırlı olabilir.
WITH zayif AS (
    SELECT component,count(*) AS n FROM pgr_connectedComponents(
       'SELECT id,source,target,metre AS cost FROM public.seattle_rota_agi'
    ) GROUP BY component
), guclu AS (
    SELECT component,count(*) AS n FROM pgr_strongComponents(
       'SELECT id,source,target,cost,reverse_cost FROM public.seattle_rota_agi'
    ) GROUP BY component
)
SELECT count(DISTINCT kesim_id) AS kaynak_kesim, count(*) AS kenar,
       round((sum(metre)/1000)::numeric,2) AS km,
       (SELECT sum(n) FROM zayif) AS dugum,
       (SELECT count(*) FROM zayif) AS bagimsiz_ag,
       (SELECT max(n) FROM zayif) AS en_buyuk_ag_dugum,
       (SELECT max(n) FROM guclu) AS karsilikli_erisim_dugum,
       count(*) FILTER (WHERE cost<=0 AND reverse_cost<=0) AS gecilemez
FROM public.seattle_rota_agi;
