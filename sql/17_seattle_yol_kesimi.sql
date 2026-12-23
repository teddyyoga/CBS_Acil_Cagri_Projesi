-- 16 sonrası. Seattle yolları için Ankara ile aynı eğitim hızları (km/sa).
BEGIN;
CREATE TEMP TABLE seattle17 ON COMMIT DROP AS
WITH hizlar(tur,tavan) AS (
    VALUES ('trunk',60),('primary',50),('secondary',40),('tertiary',35),
           ('residential',25),('living_street',15),('unclassified',25),
           ('primary_link',30),('secondary_link',30),('tertiary_link',30),('trunk_link',30)
), parca AS (
    SELECT p.bolge_id,p.osm_id::text,p.name AS yol_adi,p.fclass AS yol_turu,
           p.oneway AS yon,NULLIF(p.maxspeed,0) AS hiz_siniri,
           LEAST(tavan,NULLIF(p.maxspeed,0)) AS simulasyon_hizi,
           ST_Length(p.geom::geography)::numeric AS uzunluk_m,p.geom AS geometri
    FROM public.seattle_pilot_yollar p JOIN hizlar ON p.fclass=tur
)
SELECT *,uzunluk_m*3.6/simulasyon_hizi AS ornek_sure_sn FROM parca;

LOCK TABLE public.yol_kesimi IN SHARE ROW EXCLUSIVE MODE;
DO $$
DECLARE
    bid bigint;
    sinir geometry;
BEGIN
    SELECT bolge_id,pilot_siniri INTO STRICT bid,sinir FROM public.bolge
    WHERE ulke_kodu='US' AND sehir='Seattle';
    IF NOT EXISTS (SELECT FROM seattle17) OR sinir IS NULL OR EXISTS (
        SELECT FROM seattle17 WHERE bolge_id IS DISTINCT FROM bid
        OR yon IS NULL OR yon NOT IN ('B','F','T') OR uzunluk_m<=0
        OR NOT ST_Covers(sinir,geometri) OR NOT ST_IsValid(geometri)
    ) THEN RAISE EXCEPTION 'Seattle aday parçalarını kontrol edin.'; END IF;

    IF NOT EXISTS (SELECT FROM public.yol_kesimi WHERE bolge_id=bid) THEN
        INSERT INTO public.yol_kesimi
            (bolge_id,osm_id,yol_adi,yol_turu,yon,hiz_siniri,simulasyon_hizi,
             uzunluk_m,geometri,ornek_sure_sn)
        SELECT bolge_id,osm_id,yol_adi,yol_turu,yon,hiz_siniri,simulasyon_hizi,
               uzunluk_m,geometri,ornek_sure_sn
        FROM seattle17 ORDER BY osm_id,ST_AsEWKB(geometri);
    END IF;

    -- Aynı OSM kimliğinin birden fazla kırpılmış parçası olabilir.
    IF (SELECT count(*) FROM public.yol_kesimi WHERE bolge_id=bid)
        <> (SELECT count(*) FROM seattle17) OR EXISTS (
        SELECT osm_id,yol_adi,yol_turu,yon::text,hiz_siniri,simulasyon_hizi,
               uzunluk_m,ornek_sure_sn,ST_AsEWKB(geometri) FROM seattle17
        EXCEPT ALL
        SELECT osm_id,yol_adi,yol_turu,yon::text,hiz_siniri,simulasyon_hizi,
               uzunluk_m,ornek_sure_sn,ST_AsEWKB(geometri)
        FROM public.yol_kesimi WHERE bolge_id=bid
    ) THEN RAISE EXCEPTION 'Seattle kesimleri kaynakla uyuşmuyor. Aktarım durduruldu.'; END IF;
END $$;
COMMIT;

SELECT b.bolge_id,b.sehir,count(*) AS kesim,
       round(sum(y.uzunluk_m)/1000,2) AS toplam_km,
       count(*) FILTER (WHERE y.yon='B') AS cift_yon,
       count(*) FILTER (WHERE y.yon IN ('F','T')) AS tek_yon,
       count(*) FILTER (WHERE y.hiz_siniri IS NULL) AS hiz_belirtilmemis,
       count(*) FILTER (WHERE NOT ST_Covers(b.pilot_siniri,y.geometri)) AS sinir_disinda
FROM public.yol_kesimi y JOIN public.bolge b USING(bolge_id)
WHERE b.sehir IN ('Ankara','Seattle')
GROUP BY b.bolge_id,b.sehir ORDER BY b.bolge_id;
