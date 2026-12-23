-- 13. adım. Yalnızca yapay erişim girişimlerini kaydeder. Kart okumalarını engellemez.
BEGIN;
CREATE TABLE IF NOT EXISTS public.erisim_kaydi (
    erisim_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    vaka_id bigint NOT NULL REFERENCES public.vaka_ozeti(vaka_id),
    gorevlendirme_id bigint NOT NULL REFERENCES public.gorevlendirme(gorevlendirme_id),
    erisen_kullanici_id bigint NOT NULL REFERENCES public.kullanici(kullanici_id),
    erisim_zamani timestamptz NOT NULL,
    islem_rolu text NOT NULL,
    sonuc text NOT NULL CHECK (sonuc IN ('izin','ret')),
    gerekce text NOT NULL,
    UNIQUE(vaka_id,gorevlendirme_id,erisen_kullanici_id,erisim_zamani)
);
-- Bu denetim simülasyon kaydını hesaplar. Gerçek kullanıcı kimlik doğrulaması sağlamaz.
-- Tamamlanmış görevde yalnız atama ile varış arasındaki geçmiş denemeler modellenir.
CREATE OR REPLACE FUNCTION public.ankara_demo_erisim() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    g public.gorevlendirme%ROWTYPE;
    v public.vaka_ozeti%ROWTYPE;
    kapanis timestamptz;
BEGIN
    SELECT * INTO STRICT g FROM public.gorevlendirme WHERE gorevlendirme_id=NEW.gorevlendirme_id;
    SELECT * INTO STRICT v FROM public.vaka_ozeti WHERE vaka_id=NEW.vaka_id;
    SELECT kapanis_zamani INTO STRICT kapanis FROM public.olay WHERE olay_id=g.olay_id;
    SELECT rol INTO STRICT NEW.islem_rolu FROM public.kullanici WHERE kullanici_id=NEW.erisen_kullanici_id;
    NEW.gerekce := CASE
      WHEN v.olay_id<>g.olay_id THEN 'farkli_olay'
      WHEN NEW.islem_rolu<>'ekip' OR g.ekip_kullanici_id<>NEW.erisen_kullanici_id THEN 'yetkisiz_kullanici'
      WHEN g.durum='iptal' OR NEW.erisim_zamani<g.atama_zamani
        OR NEW.erisim_zamani>=kapanis OR NEW.erisim_zamani>=g.varis_zamani THEN 'gorev_disinda'
      WHEN v.eslesme_dogrulama_zamani IS NULL OR NEW.erisim_zamani<v.eslesme_dogrulama_zamani
        THEN 'eslesme_bekliyor'
      ELSE 'dogrulandi' END;
    NEW.sonuc := CASE WHEN NEW.gerekce='dogrulandi' THEN 'izin' ELSE 'ret' END;
    RETURN NEW;
END $$;
CREATE OR REPLACE TRIGGER demo_erisim_kontrol BEFORE INSERT ON public.erisim_kaydi
FOR EACH ROW EXECUTE FUNCTION public.ankara_demo_erisim();

DO $$
BEGIN
    LOCK TABLE public.erisim_kaydi IN SHARE ROW EXCLUSIVE MODE;
    IF EXISTS (SELECT FROM public.erisim_kaydi e JOIN public.vaka_ozeti v USING(vaka_id)
               JOIN public.olay o USING(olay_id) WHERE o.bolge_id=1) THEN
        RAISE NOTICE 'Ankara erişim kayıtları korundu.';
        RETURN;
    END IF;
    WITH ornek13 AS (
        SELECT g.*,o.kapanis_zamani,
               row_number() OVER(PARTITION BY g.durum ORDER BY g.gorevlendirme_id) AS n
        FROM public.gorevlendirme g JOIN public.olay o USING(olay_id)
        WHERE o.bolge_id=1 AND g.durum IN ('aktif','tamamlandi')
    )
    INSERT INTO public.erisim_kaydi(vaka_id,gorevlendirme_id,erisen_kullanici_id,erisim_zamani)
    SELECT v.vaka_id,g.gorevlendirme_id,x.kisi,x.zaman
    FROM ornek13 g JOIN public.vaka_ozeti v USING(olay_id)
    CROSS JOIN LATERAL (
        SELECT g.ekip_kullanici_id AS kisi,g.atama_zamani+interval '30 seconds' AS zaman
        UNION ALL
        SELECT (SELECT min(kullanici_id) FROM public.kullanici WHERE rol='ekip'
                AND kullanici_id<>g.ekip_kullanici_id),g.atama_zamani+interval '40 seconds'
        WHERE g.durum='aktif'
        UNION ALL
        SELECT g.ekip_kullanici_id,g.kapanis_zamani+interval '1 minute'
        WHERE g.durum='tamamlandi' AND g.n<=15
    ) x;
    IF (SELECT count(*)<>255 OR count(DISTINCT e.vaka_id)<>225
        OR count(*) FILTER (WHERE e.sonuc='izin')<>220
        OR count(*) FILTER (WHERE e.gerekce='yetkisiz_kullanici')<>15
        OR count(*) FILTER (WHERE e.gerekce='gorev_disinda')<>15
        OR count(*) FILTER (WHERE e.gerekce='eslesme_bekliyor')<>5
        FROM public.erisim_kaydi e JOIN public.vaka_ozeti v USING(vaka_id)
        JOIN public.olay o USING(olay_id) WHERE o.bolge_id=1) THEN
        RAISE EXCEPTION 'Ankara demo sayıları uyuşmadı. 08 ve 12 sonuçlarını kontrol edin.';
    END IF;
END $$;
COMMIT;

SELECT count(*) AS toplam_deneme, count(DISTINCT e.vaka_id) AS farkli_kart,
       count(*) FILTER (WHERE e.sonuc='izin') AS izin,
       count(*) FILTER (WHERE e.sonuc='ret') AS toplam_ret,
       count(*) FILTER (WHERE e.gerekce='yetkisiz_kullanici') AS yetkisiz,
       count(*) FILTER (WHERE e.gerekce='gorev_disinda') AS gorev_disinda,
       count(*) FILTER (WHERE e.gerekce='eslesme_bekliyor') AS eslesme_bekliyor
FROM public.erisim_kaydi e JOIN public.vaka_ozeti v USING(vaka_id)
JOIN public.olay o USING(olay_id) WHERE o.bolge_id=1;
