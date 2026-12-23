-- Seattle eğitim pilotu. Ham yollar ve Ankara kayıtları korunur.
BEGIN;
LOCK TABLE public.bolge IN SHARE ROW EXCLUSIVE MODE;
DO $$
DECLARE
    sinir geometry := ST_MakeEnvelope(-122.355,47.583,-122.281,47.6432,4326);
BEGIN
    IF NOT EXISTS (SELECT FROM public.seattle_yollar WHERE ST_Intersects(geom,sinir)) THEN
        RAISE EXCEPTION 'Seattle pilot sınırında kaynak yol bulunamadı.';
    END IF;
    IF NOT EXISTS (SELECT FROM public.bolge WHERE ulke_kodu='US' AND sehir='Seattle') THEN
        INSERT INTO public.bolge(ulke_kodu,sehir,saat_dilimi,pilot_siniri)
        VALUES ('US','Seattle','America/Los_Angeles',sinir);
    ELSIF (SELECT count(*) FROM public.bolge WHERE ulke_kodu='US' AND sehir='Seattle')<>1
       OR NOT EXISTS (SELECT FROM public.bolge WHERE ulke_kodu='US' AND sehir='Seattle'
                      AND saat_dilimi='America/Los_Angeles' AND ST_Equals(pilot_siniri,sinir)) THEN
        RAISE EXCEPTION 'Mevcut Seattle kaydının sınırını ve saat dilimini kontrol edin.';
    END IF;
END $$;

CREATE OR REPLACE VIEW public.seattle_pilot_yollar AS
SELECT row_number() OVER (ORDER BY s.osm_id,d.path,ST_AsEWKB(d.geom)) AS id,
       b.bolge_id,s.osm_id,s.fclass,s.name,s.oneway,s.maxspeed,s.bridge,s.tunnel,s.layer,
       d.geom::geometry(LineString,4326) AS geom
FROM public.bolge b JOIN public.seattle_yollar s ON ST_Intersects(s.geom,b.pilot_siniri)
CROSS JOIN LATERAL ST_Dump(ST_CollectionExtract(
    CASE WHEN ST_CoveredBy(s.geom,b.pilot_siniri) THEN s.geom
         ELSE ST_Intersection(s.geom,b.pilot_siniri) END,2)) d
WHERE b.ulke_kodu='US' AND b.sehir='Seattle' AND ST_Length(d.geom)>0;
COMMIT;

SELECT b.bolge_id,b.sehir,b.saat_dilimi,
       round((ST_Area(b.pilot_siniri::geography)/1000000)::numeric,2) AS alan_km2,
       (SELECT count(*) FROM public.seattle_yollar) AS ham_kayit,
       count(*) AS kirpilmis_parca,
       count(*) FILTER (WHERE NOT ST_Covers(b.pilot_siniri,p.geom)) AS sinir_disinda,
       count(*) FILTER (WHERE NOT ST_IsValid(p.geom)) AS gecersiz,
       count(*) FILTER (WHERE p.fclass IN ('residential','secondary','primary','primary_link',
           'tertiary','secondary_link','living_street','trunk','trunk_link','tertiary_link',
           'unclassified')) AS aday_parca
FROM public.seattle_pilot_yollar p JOIN public.bolge b USING(bolge_id)
GROUP BY b.bolge_id;
