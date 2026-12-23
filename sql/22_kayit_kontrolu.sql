-- İki pilotun ortak 13 ana tablosu. Seattle harita çıktısı ayrı tutulur.
WITH sayim(no,tablo,kayit) AS (
    VALUES
    (1,'bolge',(SELECT count(*) FROM public.bolge)),
    (2,'kullanici',(SELECT count(*) FROM public.kullanici)),
    (3,'yol_kesimi',(SELECT count(*) FROM public.yol_kesimi)),
    (4,'ambulans',(SELECT count(*) FROM public.ambulans)),
    (5,'olay',(SELECT count(*) FROM public.olay)),
    (6,'cagri',(SELECT count(*) FROM public.cagri)),
    (7,'cagri_karari',(SELECT count(*) FROM public.cagri_karari)),
    (8,'gorevlendirme',(SELECT count(*) FROM public.gorevlendirme)),
    (9,'aday_rota',(SELECT count(*) FROM public.aday_rota)),
    (10,'rota_kesimi',(SELECT count(*) FROM public.rota_kesimi)),
    (11,'yol_kapanmasi',(SELECT count(*) FROM public.yol_kapanmasi)),
    (12,'vaka_ozeti',(SELECT count(*) FROM public.vaka_ozeti)),
    (13,'erisim_kaydi',(SELECT count(*) FROM public.erisim_kaydi))
)
SELECT no,tablo,kayit,200 AS hedef,greatest(200-kayit,0) AS eksik,
       CASE WHEN kayit>=200 THEN 'Tamam' ELSE 'Hedef altında' END AS durum
FROM sayim ORDER BY eksik DESC,no;
