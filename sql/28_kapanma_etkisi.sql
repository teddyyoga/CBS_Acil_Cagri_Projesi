-- Analiz 2. Ankara simülasyonunda yol kapanmasının süreye etkisi.
-- Yalnızca kayıtlı adaylar karşılaştırılır. Süre farkı ilk adayla hesaplanır.
WITH aday AS (
    SELECT k.gorev,k.olay_id,k.ambulans_kodu,k.senaryo_zamani,
           k.alternatif_no,k.yol_durumu,r.tahmini_sn,r.uzunluk_m
    FROM public.ankara_kapanma_kontrol k
    JOIN public.aday_rota r USING (rota_id)
), ozet AS (
    SELECT gorev,olay_id,ambulans_kodu,senaryo_zamani,
           max(yol_durumu) FILTER (WHERE alternatif_no=1) AS ilk_durum,
           max(tahmini_sn) FILTER (WHERE alternatif_no=1) AS ilk_sn,
           bool_or(yol_durumu='dogrulama_gerekli') AS belirsiz
    FROM aday GROUP BY gorev,olay_id,ambulans_kodu,senaryo_zamani
), secim AS (
    SELECT DISTINCT ON (gorev) gorev,alternatif_no,tahmini_sn,uzunluk_m
    FROM aday WHERE yol_durumu='acik'
    ORDER BY gorev,tahmini_sn,alternatif_no
)
SELECT o.gorev,o.olay_id,o.ambulans_kodu,o.senaryo_zamani,o.ilk_durum,
       s.alternatif_no AS secilen_aday,
       round((s.uzunluk_m/1000)::numeric,3) AS secilen_km,
       round((o.ilk_sn/60)::numeric,2) AS ilk_dk,
       round((s.tahmini_sn/60)::numeric,2) AS secilen_dk,
       round(((s.tahmini_sn-o.ilk_sn)/60)::numeric,2) AS fark_dk,
       CASE WHEN s.alternatif_no=1 THEN 'ilk_rota'
            WHEN s.alternatif_no IS NOT NULL THEN 'alternatif'
            WHEN o.belirsiz THEN 'dogrulama_gerekli'
            ELSE 'acik_aday_yok' END AS sonuc
FROM ozet o LEFT JOIN secim s USING(gorev)
ORDER BY fark_dk DESC NULLS FIRST,o.gorev;
