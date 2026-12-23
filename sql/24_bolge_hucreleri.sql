-- İki gerçek pilot ve 198 yapay analiz bölgesi. İdari sınır veya yeni şehir değildir.
-- Mevcut beş alan korunur. Alt bölgelerde sehir alanı sentetik bölge etiketidir.
-- Şehir bazlı analizlerde bolge_hucreleri.ana_sehir kullanılır.
BEGIN;
LOCK TABLE public.bolge IN SHARE ROW EXCLUSIVE MODE;
CREATE TEMP TABLE grid24 ON COMMIT DROP AS
WITH pilot AS (
    SELECT bolge_id,sehir,ulke_kodu,saat_dilimi,pilot_siniri AS g
    FROM public.bolge WHERE (bolge_id=1 AND sehir='Ankara') OR (bolge_id=2 AND sehir='Seattle')
)
SELECT bolge_id AS ana_id,ulke_kodu,saat_dilimi,
       sehir||' [SIM-'||lpad((y*11+x+1)::text,3,'0')||']' AS etiket,
       ST_Intersection(g,ST_MakeEnvelope(
        ST_XMin(g)+(ST_XMax(g)-ST_XMin(g))*x/11.0,
        ST_YMin(g)+(ST_YMax(g)-ST_YMin(g))*y/9.0,
        ST_XMin(g)+(ST_XMax(g)-ST_XMin(g))*(x+1)/11.0,
        ST_YMin(g)+(ST_YMax(g)-ST_YMin(g))*(y+1)/9.0,4326)) AS geom
FROM pilot CROSS JOIN generate_series(0,10) AS a(x)
           CROSS JOIN generate_series(0,8) AS b(y);
DO $$
BEGIN
    IF (SELECT count(*) FROM grid24)<>198 OR EXISTS (
        SELECT FROM grid24 WHERE ST_GeometryType(geom)<>'ST_Polygon'
          OR ST_IsEmpty(geom) OR NOT ST_IsValid(geom) OR ST_Area(geom)<=0
    ) THEN RAISE EXCEPTION 'Pilot veya hücre geometrisi beklenen yapıda değil.'; END IF;
    INSERT INTO public.bolge(ulke_kodu,sehir,saat_dilimi,pilot_siniri)
    SELECT ulke_kodu,etiket,saat_dilimi,geom FROM grid24 g
    WHERE NOT EXISTS (SELECT FROM public.bolge b WHERE b.sehir=g.etiket)
    ORDER BY ana_id,etiket;
    IF EXISTS (
        SELECT FROM grid24 g LEFT JOIN public.bolge b ON b.sehir=g.etiket
        GROUP BY g.etiket HAVING count(b.bolge_id)<>1 OR NOT bool_and(
            b.ulke_kodu=g.ulke_kodu AND b.saat_dilimi=g.saat_dilimi
            AND ST_Equals(b.pilot_siniri,g.geom))
    ) THEN RAISE EXCEPTION 'Mevcut bölge etiketi veya sınırı uyuşmuyor.'; END IF;
END $$;

CREATE OR REPLACE VIEW public.bolge_hucreleri AS
SELECT b.bolge_id,p.bolge_id AS ana_id,p.sehir AS ana_sehir,b.sehir AS etiket,
       b.pilot_siniri AS geom
FROM public.bolge p CROSS JOIN generate_series(1,99) AS n(i)
JOIN public.bolge b ON true
WHERE p.bolge_id IN (1,2) AND b.sehir=p.sehir||' [SIM-'||lpad(i::text,3,'0')||']'
  AND b.ulke_kodu=p.ulke_kodu;
COMMIT;

WITH kontrol AS (
    SELECT h.*,EXISTS (
        SELECT FROM public.yol_kesimi k WHERE k.bolge_id=h.ana_id
        AND k.geometri && h.geom AND ST_Relate(k.geometri,h.geom,'1********')
    ) AS yol_var FROM public.bolge_hucreleri h
)
SELECT ana_sehir,count(*) AS hucre,count(*) FILTER (WHERE yol_var) AS yollu,
       count(*) FILTER (WHERE NOT yol_var) AS yolsuz,
       (SELECT count(*) FROM public.bolge) AS toplam_bolge
FROM kontrol GROUP BY ana_sehir ORDER BY ana_sehir;
