-- Analiz 3. Ankara'da olay türüne göre atamadan varışa geçen yapay süre.
-- Yalnızca tamamlanmış ve geçerli zamanlı görevler süre hesabına girer.
WITH gorev AS (
    SELECT o.olay_turu,g.durum,
           CASE WHEN g.durum='tamamlandi' AND g.varis_zamani>=g.atama_zamani
                THEN EXTRACT(EPOCH FROM (g.varis_zamani-g.atama_zamani))/60
           END AS dk
    FROM public.gorevlendirme g
    JOIN public.olay o USING (olay_id)
    JOIN public.bolge b USING (bolge_id)
    WHERE b.bolge_id=1 AND b.sehir='Ankara'
)
SELECT CASE WHEN grouping(olay_turu)=1 THEN 'GENEL' ELSE olay_turu END AS olay_turu,
       count(*) AS toplam_gorev,
       count(dk) AS varis_sayisi,
       count(*) FILTER (WHERE durum='aktif') AS aktif,
       count(*) FILTER (WHERE durum='iptal') AS iptal,
       round(avg(dk),2) AS ortalama_dk,
       round((percentile_cont(0.5) WITHIN GROUP (ORDER BY dk))::numeric,2) AS medyan_dk
FROM gorev
GROUP BY GROUPING SETS ((olay_turu),())
ORDER BY grouping(olay_turu),ortalama_dk DESC NULLS LAST,olay_turu;
