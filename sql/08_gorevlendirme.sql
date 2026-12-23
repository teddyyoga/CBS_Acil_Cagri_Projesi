-- Ankara eğitim senaryosu. 07 sonrasında dosyanın tamamını çalıştırın.
-- Süreler yapaydır. Yol ağı tahmini veya gerçek ambulans performansı değildir.
BEGIN;
CREATE TABLE IF NOT EXISTS public.gorevlendirme (
    gorevlendirme_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    olay_id bigint NOT NULL REFERENCES public.olay(olay_id),
    ambulans_id bigint NOT NULL REFERENCES public.ambulans(ambulans_id),
    ekip_kullanici_id bigint NOT NULL REFERENCES public.kullanici(kullanici_id),
    atama_zamani timestamptz NOT NULL,
    varis_zamani timestamptz,
    durum text NOT NULL CHECK (durum IN ('aktif','tamamlandi','iptal')),
    CHECK (varis_zamani IS NULL OR varis_zamani >= atama_zamani),
    CHECK ((durum='tamamlandi' AND varis_zamani IS NOT NULL)
        OR (durum='iptal' AND varis_zamani IS NULL) OR durum='aktif')
);
CREATE UNIQUE INDEX IF NOT EXISTS gorev_aktif_arac
    ON public.gorevlendirme(ambulans_id) WHERE durum='aktif';
CREATE UNIQUE INDEX IF NOT EXISTS gorev_aktif_ekip
    ON public.gorevlendirme(ekip_kullanici_id) WHERE durum='aktif';
CREATE INDEX IF NOT EXISTS gorev_olay_zaman ON public.gorevlendirme(olay_id,atama_zamani);

CREATE OR REPLACE FUNCTION public.gorev_denetle() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP='UPDATE' AND OLD.varis_zamani IS NOT NULL AND
       (NEW.varis_zamani, NEW.atama_zamani, NEW.ekip_kullanici_id, NEW.ambulans_id, NEW.olay_id)
       IS DISTINCT FROM
       (OLD.varis_zamani, OLD.atama_zamani, OLD.ekip_kullanici_id, OLD.ambulans_id, OLD.olay_id)
    THEN RAISE EXCEPTION 'Varış kaydı sabittir'; END IF;
    IF NOT EXISTS (SELECT FROM public.kullanici WHERE kullanici_id=NEW.ekip_kullanici_id AND rol='ekip')
    THEN RAISE EXCEPTION 'Sorumlu kullanıcı ekip üyesi olmalı'; END IF;
    IF NOT EXISTS (
        SELECT FROM public.olay o JOIN public.ambulans a ON a.bolge_id=o.bolge_id
        WHERE o.olay_id=NEW.olay_id AND a.ambulans_id=NEW.ambulans_id
          AND NEW.atama_zamani>=o.acilis_zamani
          AND (o.kapanis_zamani IS NULL OR coalesce(NEW.varis_zamani,NEW.atama_zamani)<=o.kapanis_zamani)
          AND (NEW.durum<>'aktif' OR (o.durum='acik' AND a.musaitlik='gorevde'))
    ) THEN RAISE EXCEPTION 'Bölge, görev durumu veya olay zamanı uyuşmuyor'; END IF;
    RETURN NEW;
END $$;
CREATE OR REPLACE TRIGGER gorev_kontrol BEFORE INSERT OR UPDATE ON public.gorevlendirme
FOR EACH ROW EXECUTE FUNCTION public.gorev_denetle();

DO $$
DECLARE
    r record;
    arac bigint;
    ekip bigint;
    bas timestamptz;
    hal text;
BEGIN
    LOCK TABLE public.gorevlendirme IN SHARE ROW EXCLUSIVE MODE;
    IF EXISTS (SELECT FROM public.gorevlendirme g JOIN public.olay o USING(olay_id) WHERE o.bolge_id=1)
    THEN RAISE NOTICE 'Ankara atamaları zaten var. Yeni kayıt eklenmedi.'; RETURN; END IF;
    IF (SELECT count(*) FROM public.olay WHERE bolge_id=1 AND durum='acik')<>15 OR
       (SELECT count(*) FROM public.olay WHERE bolge_id=1 AND durum='kapali')<>285 OR
       (SELECT count(*) FROM public.ambulans WHERE bolge_id=1 AND musaitlik='gorevde')<>15 OR
       (SELECT count(DISTINCT k.yeni_olay_id) FROM public.cagri_karari k
        JOIN public.olay o ON o.olay_id=k.yeni_olay_id WHERE o.bolge_id=1 AND k.islem_turu='baglama')<>300
    THEN RAISE EXCEPTION 'Önce Ankara olaylarını, araçları ve 07 sonuçlarını kontrol edin'; END IF;

    -- Tarihsel örneklerde bugünkü müsait araçlardan bir test havuzu kullanılır.
    -- Geçmiş konum bilinmediği için en yakın araç iddiası yoktur.
    FOR r IN SELECT o.*,row_number() OVER (PARTITION BY durum ORDER BY acilis_zamani,olay_id) AS n
             FROM public.olay o WHERE bolge_id=1 ORDER BY acilis_zamani,olay_id
    LOOP
        bas := r.acilis_zamani + interval '90 seconds';
        hal := CASE WHEN r.durum='acik' THEN 'aktif' WHEN r.n%19=0 THEN 'iptal' ELSE 'tamamlandi' END;
        -- Aynı araç veya sorumlu ekip üyesi için çakışan senaryo aralıklarını atla.
        SELECT a.ambulans_id INTO STRICT arac FROM public.ambulans a
        WHERE a.bolge_id=1 AND a.musaitlik=CASE WHEN hal='aktif' THEN 'gorevde' ELSE 'musait' END
          AND NOT EXISTS (SELECT FROM public.gorevlendirme g JOIN public.olay o USING(olay_id)
                          WHERE g.ambulans_id=a.ambulans_id AND (o.kapanis_zamani IS NULL OR o.kapanis_zamani>bas))
        ORDER BY md5(r.olay_id::text||':'||a.ambulans_id::text) LIMIT 1;
        SELECT k.kullanici_id INTO STRICT ekip FROM public.kullanici k
        WHERE k.rol='ekip' AND NOT EXISTS (
            SELECT FROM public.gorevlendirme g JOIN public.olay o USING(olay_id)
            WHERE g.ekip_kullanici_id=k.kullanici_id AND (o.kapanis_zamani IS NULL OR o.kapanis_zamani>bas))
        ORDER BY md5(r.olay_id::text||':'||k.kullanici_id::text) LIMIT 1;
        INSERT INTO public.gorevlendirme(olay_id,ambulans_id,ekip_kullanici_id,atama_zamani,varis_zamani,durum)
        VALUES (r.olay_id,arac,ekip,bas,
            CASE WHEN hal='tamamlandi' THEN bas + make_interval(secs => 240+(r.n*137)%961) END,hal);
    END LOOP;
END $$;
COMMIT;

SELECT count(*) AS toplam, count(DISTINCT g.olay_id) AS farkli_olay,
       count(g.varis_zamani) AS varis,
       count(*) FILTER (WHERE g.durum='iptal') AS iptal,
       count(*) FILTER (WHERE g.durum='aktif') AS aktif,
       count(*) FILTER (WHERE g.durum='aktif' AND g.varis_zamani IS NULL) AS varis_bekleyen,
       round(avg(extract(epoch FROM g.varis_zamani-g.atama_zamani)/60)
             FILTER (WHERE g.durum<>'iptal'),2) AS ortalama_dakika
FROM public.gorevlendirme g JOIN public.olay o USING(olay_id) WHERE o.bolge_id=1;
