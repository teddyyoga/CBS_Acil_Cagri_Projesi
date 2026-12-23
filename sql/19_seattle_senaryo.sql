-- Seattle eğitim senaryosu. Ağ değişirse örnek noktalar değişebilir.
CREATE OR REPLACE VIEW public.seattle_senaryo AS
WITH ana AS (
    SELECT node,component FROM pgr_strongComponents(
        'SELECT id,source,target,cost,reverse_cost FROM public.seattle_rota_agi'
    )
), buyuk AS (
    SELECT component FROM ana GROUP BY component ORDER BY count(*) DESC,component LIMIT 1
), noktalar AS (
    SELECT DISTINCT ON (v.node) v.node,v.pt
    FROM public.seattle_rota_agi a
    CROSS JOIN LATERAL (VALUES (a.source,ST_StartPoint(a.geom)),
                               (a.target,ST_EndPoint(a.geom))) v(node,pt)
    JOIN ana s ON s.node=v.node JOIN buyuk b ON b.component=s.component
    ORDER BY v.node,a.id
), ornek AS (
    SELECT row_number() OVER (ORDER BY md5(ST_AsEWKB(pt)::text),node) AS no,node,pt
    FROM noktalar ORDER BY no LIMIT 200
)
SELECT a.no AS senaryo_id,a.node AS source,b.node AS target,
       a.pt::geometry(Point,4326) AS ambulans_konumu,
       b.pt::geometry(Point,4326) AS olay_konumu
FROM ornek a JOIN ornek b ON b.no=a.no+100;

-- Eğitim hızlarına göre yönlü rota testi. Gerçek varış sürelerini ölçmez.
SELECT count(*) AS senaryo,
       count(DISTINCT c.source) AS ambulans_noktasi,
       count(DISTINCT c.target) AS olay_noktasi,
       count(*) FILTER (WHERE r.agg_cost>0) AS rota_var,
       count(*) FILTER (WHERE r.agg_cost IS NULL OR r.agg_cost<=0) AS rota_yok,
       round(avg(r.agg_cost)::numeric/60,2) AS ortalama_simulasyon_dk
FROM public.seattle_senaryo c LEFT JOIN pgr_dijkstraCost(
    'SELECT id,source,target,cost,reverse_cost FROM public.seattle_rota_agi',
    'SELECT source,target FROM public.seattle_senaryo',true
) r ON r.start_vid=c.source AND r.end_vid=c.target;
