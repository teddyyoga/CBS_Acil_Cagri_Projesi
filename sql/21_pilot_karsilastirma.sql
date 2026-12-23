-- İki pilotta seçilen yol sınıflarını karşılaştırır. Alan su yüzeylerini de içerir.
-- Tek yön payı uzunluğa göre hesaplanır. Hız bilgisi kayıt oranı kesim sayısına göredir.
WITH ozet AS (
    SELECT b.bolge_id,b.sehir,
           ST_Area(b.pilot_siniri::geography)::numeric/1000000 AS alan,
           count(*) AS kesim,
           sum(y.uzunluk_m)/1000 AS km,
           100*sum(CASE WHEN y.yon IN ('F','T') THEN y.uzunluk_m ELSE 0 END)
              /NULLIF(sum(y.uzunluk_m),0) AS tek_yon,
           100.0*count(y.hiz_siniri)/count(*) AS hiz_bilgisi,
           count(*) FILTER (WHERE NOT ST_Covers(b.pilot_siniri,y.geometri)) AS sinir_disinda
    FROM public.bolge b JOIN public.yol_kesimi y USING (bolge_id)
    WHERE b.sehir='Ankara' OR (b.sehir='Seattle' AND b.ulke_kodu='US')
    GROUP BY b.bolge_id,b.sehir,b.pilot_siniri
)
SELECT sehir,round(alan,2) AS alan_km2,kesim,round(km,2) AS toplam_km,
       round(km/NULLIF(alan,0),2) AS yol_km_per_km2,
       round(tek_yon,2) AS tek_yon_yuzde,
       round(hiz_bilgisi,2) AS hiz_bilgisi_yuzde,sinir_disinda
FROM ozet ORDER BY bolge_id;
