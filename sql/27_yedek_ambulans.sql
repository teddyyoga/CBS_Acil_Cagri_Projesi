-- Analiz 1. Ankara'da her açık olay için en yakın üç müsait yedek araç.
-- Kuş uçuşu ön eleme. Mevcut görevler değişmez. Yol ve süre hesabı yapılmaz.
SELECT o.olay_id, o.olay_turu,
       CASE WHEN a.ambulans_id IS NOT NULL THEN
           row_number() OVER (PARTITION BY o.olay_id ORDER BY a.metre,a.ambulans_id)
       END AS aday_sirasi,
       a.ambulans_kodu, round(a.metre::numeric,1) AS kus_ucusu_m,
       CASE WHEN a.ambulans_id IS NULL THEN 'Aday yok' ELSE 'Yedek aday' END AS sonuc
FROM public.olay o
JOIN public.bolge b ON b.bolge_id=o.bolge_id
LEFT JOIN LATERAL (
    SELECT v.ambulans_id,v.ambulans_kodu,
           ST_Distance(v.mevcut_konum::geography,o.dogrulanan_konum::geography) AS metre
    FROM public.ambulans v
    WHERE v.bolge_id=o.bolge_id AND v.musaitlik='musait'
      AND ST_Covers(b.pilot_siniri,v.mevcut_konum)
      AND NOT EXISTS (SELECT 1 FROM public.gorevlendirme g
                      WHERE g.ambulans_id=v.ambulans_id AND g.durum='aktif')
    ORDER BY metre,v.ambulans_id LIMIT 3
) a ON true
WHERE b.bolge_id=1 AND b.sehir='Ankara' AND o.durum='acik'
  AND ST_Covers(b.pilot_siniri,o.dogrulanan_konum)
ORDER BY o.olay_id,aday_sirasi;
