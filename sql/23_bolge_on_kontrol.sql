-- Yalnızca ön kontrol. Pilot başına 11 sütun ve 9 satır.
-- Bunlar yapay analiz hücreleridir. Yolun sınır noktasına değmesi yeterli sayılmaz.
WITH pilot AS (
    SELECT bolge_id,sehir,pilot_siniri AS g
    FROM public.bolge WHERE sehir IN ('Ankara','Seattle')
), hucre AS (
    SELECT bolge_id,sehir,x,y,ST_Intersection(g,ST_MakeEnvelope(
        ST_XMin(g)+(ST_XMax(g)-ST_XMin(g))*x/11.0,
        ST_YMin(g)+(ST_YMax(g)-ST_YMin(g))*y/9.0,
        ST_XMin(g)+(ST_XMax(g)-ST_XMin(g))*(x+1)/11.0,
        ST_YMin(g)+(ST_YMax(g)-ST_YMin(g))*(y+1)/9.0,4326)) AS geom
    FROM pilot CROSS JOIN generate_series(0,10) AS a(x)
               CROSS JOIN generate_series(0,8) AS b(y)
), kontrol AS (
    SELECT h.*,EXISTS (
        SELECT 1 FROM public.yol_kesimi k
        WHERE k.bolge_id=h.bolge_id AND k.geometri && h.geom
          AND ST_Relate(k.geometri,h.geom,'1********')
    ) AS yol_var FROM hucre h
), ozet AS (
    SELECT bolge_id,sehir,count(*) AS hucre_sayisi,
           count(*) FILTER (WHERE yol_var) AS yollu,
           count(*) FILTER (WHERE NOT yol_var) AS yolsuz,
           count(*) FILTER (WHERE ST_IsEmpty(geom) OR NOT ST_IsValid(geom)
                                  OR ST_Area(geom)=0) AS sorunlu
    FROM kontrol GROUP BY bolge_id,sehir
)
SELECT o.*,
    (SELECT string_agg(column_name||' '||udt_name||
        CASE WHEN is_nullable='NO' AND column_default IS NULL AND is_identity='NO'
             THEN ' zorunlu' ELSE '' END,', ' ORDER BY ordinal_position)
     FROM information_schema.columns WHERE table_schema='public' AND table_name='bolge') AS alanlar,
    (SELECT string_agg(pg_get_constraintdef(oid),' | ') FROM pg_constraint
     WHERE conrelid='public.bolge'::regclass) AS kisitlar
FROM ozet o ORDER BY bolge_id;
