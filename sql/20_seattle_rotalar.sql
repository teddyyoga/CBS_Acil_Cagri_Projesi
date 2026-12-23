-- 19 sonrası. QGIS için hesaplanan çizgileri sakla. Ağ değişirse yeniden çalıştır.
BEGIN;
CREATE TEMP TABLE hesap20 ON COMMIT DROP AS
WITH adim AS (
    SELECT r.start_vid,r.end_vid,r.path_seq,r.cost,k.metre,
           CASE WHEN r.node=k.source THEN k.geom ELSE ST_Reverse(k.geom) END AS parca
    FROM pgr_dijkstra(
        'SELECT id,source,target,cost,reverse_cost FROM public.seattle_rota_agi',
        'SELECT source,target FROM public.seattle_senaryo',true
    ) r JOIN public.seattle_rota_agi k ON k.id=r.edge
), rota AS (
    SELECT start_vid,end_vid,sum(metre) AS m,sum(cost) AS sn,
           ST_MakeLine(parca ORDER BY path_seq) AS cizgi
    FROM adim GROUP BY start_vid,end_vid
)
SELECT s.senaryo_id,s.source,s.target,round((r.m/1000)::numeric,3) AS km,
       round((r.sn/60)::numeric,2) AS simulasyon_dk,
       r.cizgi::geometry(LineString,4326) AS geom
FROM public.seattle_senaryo s JOIN rota r ON s.source=r.start_vid AND s.target=r.end_vid
WHERE ST_Equals(ST_StartPoint(r.cizgi),s.ambulans_konumu)
  AND ST_Equals(ST_EndPoint(r.cizgi),s.olay_konumu)
  AND ST_IsValid(r.cizgi) AND abs(ST_Length(r.cizgi::geography)-r.m)<0.01;

DO $$
BEGIN
    IF (SELECT count(DISTINCT senaryo_id) FROM hesap20) <> 100 THEN
        RAISE EXCEPTION '100 rota doğrulanamadı. 18 ve 19. adımları kontrol edin.';
    END IF;
END $$;
CREATE TABLE IF NOT EXISTS public.seattle_rotalar (
    senaryo_id bigint PRIMARY KEY, source bigint NOT NULL, target bigint NOT NULL,
    km numeric NOT NULL, simulasyon_dk numeric NOT NULL,
    geom geometry(LineString,4326) NOT NULL
);
INSERT INTO public.seattle_rotalar(senaryo_id,source,target,km,simulasyon_dk,geom)
SELECT senaryo_id,source,target,km,simulasyon_dk,geom FROM hesap20
ON CONFLICT (senaryo_id) DO UPDATE SET source=excluded.source,target=excluded.target,
    km=excluded.km,simulasyon_dk=excluded.simulasyon_dk,geom=excluded.geom;
COMMIT;

SELECT count(*) AS rota_sayisi,round(avg(km),2) AS ortalama_km,
       min(km) AS en_kisa_km,max(km) AS en_uzun_km,
       round(avg(simulasyon_dk),2) AS ortalama_dk,
       count(*) FILTER (WHERE NOT ST_Covers(b.pilot_siniri,r.geom)) AS sinir_disinda
FROM public.seattle_rotalar r CROSS JOIN public.bolge b
WHERE b.ulke_kodu='US' AND b.sehir='Seattle';
