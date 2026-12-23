-- Analiz 5. Ankara eğitim verisinde kayıtlı erişim kararlarını yeniden kontrol et.
-- Yalnızca toplu sonuçlar döner. Gerçek bir erişim engelleme mekanizması değildir.
WITH denetim AS (
 SELECT e.vaka_id,e.sonuc,e.gerekce,
        CASE WHEN v.olay_id<>g.olay_id THEN 'farkli_olay'
             WHEN e.islem_rolu<>'ekip' OR e.erisen_kullanici_id<>g.ekip_kullanici_id
                  THEN 'yetkisiz_kullanici'
             WHEN g.durum='iptal' OR e.erisim_zamani<g.atama_zamani
                  OR e.erisim_zamani>=g.varis_zamani OR e.erisim_zamani>=o.kapanis_zamani
                  THEN 'gorev_disinda'
             WHEN v.eslesme_dogrulama_zamani IS NULL
                  OR e.erisim_zamani<v.eslesme_dogrulama_zamani THEN 'eslesme_bekliyor'
             ELSE 'dogrulandi' END AS beklenen
 FROM public.erisim_kaydi e
 JOIN public.vaka_ozeti v USING(vaka_id)
 JOIN public.gorevlendirme g USING(gorevlendirme_id)
 JOIN public.olay o ON o.olay_id=g.olay_id
 WHERE o.bolge_id=1
)
SELECT CASE WHEN grouping(sonuc)=1 THEN 'GENEL' ELSE sonuc END AS karar,
       gerekce,count(*) AS deneme,count(DISTINCT vaka_id) AS farkli_kart,
       round(100.0*count(*)/nullif((SELECT count(*) FROM denetim),0),2) AS pay_yuzde,
       count(*) FILTER (WHERE gerekce IS DISTINCT FROM beklenen
          OR sonuc IS DISTINCT FROM (CASE WHEN beklenen='dogrulandi' THEN 'izin' ELSE 'ret' END)
       ) AS uyumsuz_karar
FROM denetim
GROUP BY GROUPING SETS ((sonuc,gerekce),())
ORDER BY grouping(sonuc),sonuc,deneme DESC,gerekce;
