-- Analiz 4. Ankara pilotunda yapay olayların hücrelere göre dağılımı.
-- Ortak sınırdaki olay yalnızca en küçük bölge kimliğine sahip hücreye atanır.
WITH hucre AS (
    SELECT bolge_id,etiket,geom,ST_Area(geom::geography)::numeric/1000000 AS km2
    FROM public.bolge_hucreleri WHERE ana_id=1 AND ana_sehir='Ankara'
), esleme AS (
    SELECT o.olay_id,o.durum,
           (SELECT min(h.bolge_id) FROM hucre h
            WHERE ST_Covers(h.geom,o.dogrulanan_konum)) AS hucre_id
    FROM public.olay o WHERE o.bolge_id=1
), sayim AS (
    SELECT h.etiket,count(e.olay_id) AS toplam_olay,
           count(*) FILTER (WHERE e.durum='acik') AS acik_olay,
           count(*) FILTER (WHERE e.durum='kapali') AS kapali_olay,
           round(count(e.olay_id)/nullif(h.km2,0),2) AS olay_km2
    FROM hucre h LEFT JOIN esleme e ON e.hucre_id=h.bolge_id
    GROUP BY h.bolge_id,h.etiket,h.km2
)
SELECT *,sum(toplam_olay) OVER () AS eslesen_toplam,
       (SELECT count(*) FROM esleme WHERE hucre_id IS NULL) AS eslesmeyen_toplam
FROM sayim ORDER BY toplam_olay DESC,acik_olay DESC,etiket;
