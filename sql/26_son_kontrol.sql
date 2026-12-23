-- Ankara ve Seattle sonrasında 13 tablo kontrolü. Yalnızca okuma, yeni tablo oluşturmaz.
-- FK hedefleri tekrarlı sayılır. 200 satır eşiği şema kontrolünden ayrıdır.
WITH sayim(no,tablo,beklenen,mevcut,hedefler) AS (
 VALUES
 (1,'bolge',200,(SELECT count(*) FROM public.bolge),''),
 (2,'kullanici',300,(SELECT count(*) FROM public.kullanici),''),
 (3,'yol_kesimi',7029,(SELECT count(*) FROM public.yol_kesimi),'bolge'),
 (4,'ambulans',200,(SELECT count(*) FROM public.ambulans),'bolge'),
 (5,'olay',300,(SELECT count(*) FROM public.olay),'bolge'),
 (6,'cagri',470,(SELECT count(*) FROM public.cagri),'bolge kullanici olay'),
 (7,'cagri_karari',500,(SELECT count(*) FROM public.cagri_karari),'cagri kullanici olay olay'),
 (8,'gorevlendirme',300,(SELECT count(*) FROM public.gorevlendirme),'ambulans kullanici olay'),
 (9,'aday_rota',200,(SELECT count(*) FROM public.aday_rota),'gorevlendirme'),
 (10,'rota_kesimi',27601,(SELECT count(*) FROM public.rota_kesimi),'aday_rota yol_kesimi'),
 (11,'yol_kapanmasi',200,(SELECT count(*) FROM public.yol_kapanmasi),'yol_kesimi'),
 (12,'vaka_ozeti',225,(SELECT count(*) FROM public.vaka_ozeti),'olay'),
 (13,'erisim_kaydi',255,(SELECT count(*) FROM public.erisim_kaydi),'gorevlendirme kullanici vaka_ozeti')
), anahtar AS (
 SELECT s.*, k.pk, k.fk, k.gecersiz
 FROM sayim s CROSS JOIN LATERAL (
 SELECT count(*) FILTER(WHERE c.contype='p') AS pk,
 coalesce(string_agg(t.relname::text,' ' ORDER BY t.relname::text COLLATE "C") FILTER(WHERE c.contype='f'),'') AS fk,
 count(*) FILTER(WHERE NOT c.convalidated) AS gecersiz
 FROM pg_constraint c LEFT JOIN pg_class t ON t.oid=c.confrelid
 WHERE c.conrelid=to_regclass('public.'||s.tablo)
 ) k
), adim AS (
 SELECT r.*,lag(geometri) OVER(PARTITION BY rota_id ORDER BY sira_no) AS onceki
 FROM public.rota_kesimi r
), hata(no,adet) AS (
 SELECT 1,count(*) FROM public.bolge WHERE NOT ST_IsValid(pilot_siniri) OR ST_IsEmpty(pilot_siniri)
 UNION ALL SELECT 2,count(*) FROM public.kullanici WHERE rol NOT IN ('bildiren','operator','ekip')
 UNION ALL SELECT 3,count(*) FROM public.yol_kesimi y JOIN public.bolge b USING(bolge_id)
 WHERE y.yon NOT IN ('B','F','T') OR ST_Covers(b.pilot_siniri,y.geometri) IS NOT TRUE
 UNION ALL SELECT 4,count(*) FROM public.ambulans a JOIN public.bolge b USING(bolge_id)
 WHERE NOT ST_Covers(b.pilot_siniri,a.mevcut_konum) OR
 (a.musaitlik='gorevde') IS DISTINCT FROM EXISTS (SELECT FROM public.gorevlendirme g WHERE g.ambulans_id=a.ambulans_id AND g.durum='aktif')
 UNION ALL SELECT 5,count(*) FROM public.olay o JOIN public.bolge b USING(bolge_id)
 WHERE NOT ST_Covers(b.pilot_siniri,o.dogrulanan_konum) OR o.kapanis_zamani<o.acilis_zamani
 UNION ALL SELECT 6,count(*) FROM public.cagri c JOIN public.kullanici u ON u.kullanici_id=c.bildiren_kullanici_id
 LEFT JOIN public.olay o ON o.olay_id=c.guncel_olay_id WHERE u.rol<>'bildiren' OR o.bolge_id<>c.bolge_id
 UNION ALL SELECT 7,count(*) FROM public.cagri_karari k JOIN public.cagri c USING(cagri_id)
 JOIN public.kullanici u ON u.kullanici_id=k.islem_yapan_kullanici_id
 WHERE k.islem_rolu<>u.rol OR (u.rol='bildiren' AND c.bildiren_kullanici_id<>u.kullanici_id)
 UNION ALL SELECT 8,count(*) FROM public.gorevlendirme g JOIN public.olay o USING(olay_id)
 JOIN public.ambulans a ON a.ambulans_id=g.ambulans_id JOIN public.kullanici u ON u.kullanici_id=g.ekip_kullanici_id
 WHERE a.bolge_id<>o.bolge_id OR u.rol<>'ekip' OR g.atama_zamani<o.acilis_zamani
 OR g.varis_zamani<g.atama_zamani OR coalesce(g.varis_zamani,g.atama_zamani)>o.kapanis_zamani
 UNION ALL SELECT 9,count(*) FROM public.aday_rota r LEFT JOIN
 (SELECT rota_id,sum(uzunluk_m) m,sum(tahmini_sn) sn,count(*) n,max(sira_no) son FROM adim GROUP BY rota_id) k USING(rota_id)
 WHERE k.n IS NULL OR k.n<>k.son OR abs(r.uzunluk_m-k.m)>0.01 OR abs(r.tahmini_sn-k.sn)>0.01
 UNION ALL SELECT 10,count(*) FROM adim r JOIN public.yol_kesimi y USING(kesim_id)
 WHERE (r.gecis_yonu='geri' AND y.yon='F') OR (r.gecis_yonu='ileri' AND y.yon='T')
 OR NOT ST_Equals(ST_EndPoint(r.onceki),ST_StartPoint(r.geometri))
 UNION ALL SELECT 11,count(*) FROM public.yol_kapanmasi WHERE bitis<=baslangic
 UNION ALL SELECT 12,count(*) FROM public.vaka_ozeti v JOIN public.olay o USING(olay_id)
 WHERE v.eslesme_dogrulama_zamani<o.acilis_zamani OR v.eslesme_dogrulama_zamani>o.kapanis_zamani
 UNION ALL SELECT 13,count(*) FROM public.erisim_kaydi e JOIN public.vaka_ozeti v USING(vaka_id)
 JOIN public.gorevlendirme g USING(gorevlendirme_id) JOIN public.olay o ON o.olay_id=g.olay_id
 JOIN public.kullanici u ON u.kullanici_id=e.erisen_kullanici_id
 WHERE e.sonuc='izin' AND (u.rol<>'ekip' OR g.ekip_kullanici_id<>u.kullanici_id OR g.olay_id<>v.olay_id
 OR g.durum='iptal' OR v.eslesme_dogrulama_zamani IS NULL OR e.erisim_zamani<v.eslesme_dogrulama_zamani
 OR e.erisim_zamani<g.atama_zamani OR e.erisim_zamani>=g.varis_zamani OR e.erisim_zamani>=o.kapanis_zamani)
)
SELECT no,tablo,beklenen,mevcut,sum(mevcut) OVER () AS toplam_kayit,pk,fk AS bagli_tablolar,adet AS tutarsiz_satir,
 CASE WHEN pk<>1 OR fk<>hedefler OR gecersiz>0 THEN 'KISIT KONTROL'
      WHEN adet>0 THEN 'VERI KONTROL' WHEN mevcut<>beklenen THEN 'SAYI KONTROL' ELSE 'OK' END AS kontrol,
 greatest(200-mevcut,0) AS esik_200_eksik
FROM anahtar JOIN hata USING(no) ORDER BY no;
