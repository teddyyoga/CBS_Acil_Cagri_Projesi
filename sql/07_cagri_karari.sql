-- 06 sonrasında dosyanın tümünü çalıştırın. Sadece Ankara test verisi.
-- İlk 400 eşleşme 06'da kurulmuştu. Burada karar geçmişini tamamlıyoruz.
BEGIN;
CREATE TABLE IF NOT EXISTS public.cagri_karari (
    karar_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cagri_id bigint NOT NULL REFERENCES public.cagri(cagri_id),
    onceki_olay_id bigint REFERENCES public.olay(olay_id),
    yeni_olay_id bigint REFERENCES public.olay(olay_id),
    karar_zamani timestamptz NOT NULL,
    islem_turu text NOT NULL,
    islem_rolu text NOT NULL,
    islem_yapan_kullanici_id bigint NOT NULL REFERENCES public.kullanici(kullanici_id),
    sonuc text NOT NULL,
    gerekce text NOT NULL CHECK (btrim(gerekce)<>''),
    CHECK (islem_rolu = CASE WHEN islem_turu='iptal_talebi' THEN 'bildiren' ELSE 'operator' END),
    CHECK (CASE islem_turu
        WHEN 'baglama' THEN yeni_olay_id IS NOT NULL AND sonuc IN ('yeni_olay','mevcut_olay')
        WHEN 'ayirma' THEN onceki_olay_id IS NOT NULL AND yeni_olay_id IS NULL AND sonuc='ayrildi'
        WHEN 'iptal_talebi' THEN sonuc='iletildi'
        WHEN 'iptal_karari' THEN sonuc IN ('kapatildi','acik_tutuldu')
        WHEN 'suphe_kaydi' THEN sonuc='incelemede'
        WHEN 'inceleme_sonucu' THEN sonuc IN ('dogrulanamadi','yanlislikla','kasitli_asilsiz')
        ELSE false END),
    CHECK (islem_turu IN ('baglama','ayirma') OR
           (onceki_olay_id IS NULL AND yeni_olay_id IS NULL))
);
CREATE INDEX IF NOT EXISTS idx_karar_cagri_zaman ON public.cagri_karari(cagri_id,karar_zamani);

CREATE OR REPLACE FUNCTION public.karar_denetle() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
    c public.cagri%ROWTYPE;
    son text;
BEGIN
    SELECT * INTO STRICT c FROM public.cagri WHERE cagri_id=NEW.cagri_id FOR UPDATE;
    IF NEW.karar_zamani<c.bildirim_zamani OR NOT EXISTS (
        SELECT FROM public.kullanici WHERE kullanici_id=NEW.islem_yapan_kullanici_id AND rol=NEW.islem_rolu
    ) THEN RAISE EXCEPTION 'İşlem zamanı veya rol geçersiz'; END IF;
    IF EXISTS (SELECT FROM public.olay WHERE olay_id IN (NEW.onceki_olay_id,NEW.yeni_olay_id)
               AND (bolge_id<>c.bolge_id OR acilis_zamani>NEW.karar_zamani)) THEN
        RAISE EXCEPTION 'Olay bölgesi veya zamanı uyuşmuyor';
    END IF;
    IF NEW.islem_turu IN ('iptal_talebi','iptal_karari') THEN
        SELECT islem_turu INTO son FROM public.cagri_karari
        WHERE cagri_id=c.cagri_id AND islem_turu IN ('iptal_talebi','iptal_karari')
        ORDER BY karar_zamani DESC, karar_id DESC LIMIT 1;
        IF c.durum='kapali' OR EXISTS (SELECT FROM public.cagri_karari
            WHERE cagri_id=c.cagri_id AND karar_zamani>NEW.karar_zamani) THEN
            RAISE EXCEPTION 'Kapalı çağrı veya geçmiş tarihli talep';
        END IF;
        IF NEW.islem_turu='iptal_talebi' THEN
            IF NEW.islem_yapan_kullanici_id<>c.bildiren_kullanici_id THEN
                RAISE EXCEPTION 'Yalnızca bildirim sahibi talep açabilir';
            END IF;
            IF son='iptal_talebi' THEN RETURN NULL; END IF;
        ELSIF son IS DISTINCT FROM 'iptal_talebi' THEN
            RAISE EXCEPTION 'Bekleyen iptal talebi yok';
        ELSIF NEW.sonuc='kapatildi' THEN
            UPDATE public.cagri SET durum='kapali' WHERE cagri_id=c.cagri_id;
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE OR REPLACE TRIGGER karar_kontrol BEFORE INSERT ON public.cagri_karari
FOR EACH ROW EXECUTE FUNCTION public.karar_denetle();

DO $$
DECLARE
    ops bigint[];
    adet integer;
BEGIN
    LOCK TABLE public.cagri IN SHARE ROW EXCLUSIVE MODE;
    SELECT array_agg(kullanici_id ORDER BY kullanici_id) INTO ops FROM public.kullanici WHERE rol='operator';
    CREATE TEMP TABLE ornek07 ON COMMIT DROP AS
    SELECT i AS n,c.*,ops[1+(i-1)%cardinality(ops)] AS op
    FROM generate_series(1,470) AS i JOIN public.cagri c
      ON c.gonderim_id=('00000006-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid
    WHERE c.bolge_id=1;
    IF (SELECT count(*) FROM ornek07)<>470 OR ops IS NULL THEN
        RAISE EXCEPTION '06 dosyasının bildirimlerini ve operatörleri kontrol edin';
    END IF;
    SELECT count(*) INTO adet FROM public.cagri_karari JOIN ornek07 USING(cagri_id);
    IF adet>=500 THEN RAISE NOTICE 'Geçmiş zaten var. Kayıt eklenmedi.'; RETURN; END IF;
    IF adet<>0 OR EXISTS (SELECT FROM ornek07 WHERE (n<=400)<>(guncel_olay_id IS NOT NULL)
                           OR (n>400 AND durum<>'acik')) THEN
        RAISE EXCEPTION 'Beklenmeyen başlangıç durumu. Veriler değiştirilmedi.';
    END IF;
    INSERT INTO public.cagri_karari
        (cagri_id,yeni_olay_id,karar_zamani,islem_turu,islem_rolu,islem_yapan_kullanici_id,sonuc,gerekce)
    SELECT cagri_id,guncel_olay_id,bildirim_zamani+interval '45 seconds','baglama','operator',op,
           CASE WHEN n<=300 THEN 'yeni_olay' ELSE 'mevcut_olay' END,
           CASE WHEN n<=300 THEN 'İlk bildirim üzerine olay açıldı.'
                ELSE 'İkinci kişinin bildirimi aynı konum ve zamanla eşleştirildi.' END
    FROM ornek07 WHERE n<=400;

    INSERT INTO public.cagri_karari
        (cagri_id,karar_zamani,islem_turu,islem_rolu,islem_yapan_kullanici_id,sonuc,gerekce)
    SELECT cagri_id,bildirim_zamani+interval '8 seconds','iptal_talebi','bildiren',
           bildiren_kullanici_id,'iletildi','Yanlışlıkla gönderdim.'
    FROM ornek07 WHERE n BETWEEN 401 AND 430;

    INSERT INTO public.cagri_karari
        (cagri_id,karar_zamani,islem_turu,islem_rolu,islem_yapan_kullanici_id,sonuc,gerekce)
    SELECT cagri_id,bildirim_zamani+interval '40 seconds','iptal_karari','operator',op,
           CASE WHEN n<=425 THEN 'kapatildi' ELSE 'acik_tutuldu' END,
           CASE WHEN n<=425 THEN 'Senaryoda yanlış dokunma doğrulandı.'
                ELSE 'Senaryoda yanlış dokunma henüz doğrulanamadı.' END
    FROM ornek07 WHERE n BETWEEN 401 AND 430;

    INSERT INTO public.cagri_karari
        (cagri_id,karar_zamani,islem_turu,islem_rolu,islem_yapan_kullanici_id,sonuc,gerekce)
    SELECT cagri_id,bildirim_zamani+interval '25 seconds','suphe_kaydi','operator',op,
           'incelemede','Yapay senaryoda sözlü adres ile işaretlenen konum farklı.'
    FROM ornek07 WHERE n BETWEEN 431 AND 450;

    INSERT INTO public.cagri_karari
        (cagri_id,karar_zamani,islem_turu,islem_rolu,islem_yapan_kullanici_id,sonuc,gerekce)
    SELECT cagri_id,bildirim_zamani+interval '90 seconds','inceleme_sonucu','operator',op,
           CASE WHEN n<=445 THEN 'dogrulanamadi' ELSE 'kasitli_asilsiz' END,
           CASE WHEN n<=445 THEN 'Konum farkı tek başına kasıt kanıtı sağlamıyor.'
                ELSE 'Yapay senaryoda bildiren, olayı bilerek uydurduğunu açıkça beyan etti.' END
    FROM ornek07 WHERE n BETWEEN 431 AND 450;
    IF (SELECT count(*) FROM public.cagri_karari JOIN ornek07 USING(cagri_id))<>500 THEN
        RAISE EXCEPTION '500 geçmiş kaydı oluşmadı';
    END IF;
END $$;
COMMIT;

SELECT count(*) AS toplam,
       count(*) FILTER (WHERE islem_turu='baglama') AS baglama,
       count(*) FILTER (WHERE islem_turu='iptal_talebi') AS iptal_talebi,
       count(*) FILTER (WHERE sonuc='kapatildi' AND c.durum='kapali') AS kapatilan,
       count(*) FILTER (WHERE sonuc='acik_tutuldu' AND c.durum='acik') AS acik_tutulan,
       count(*) FILTER (WHERE islem_turu='suphe_kaydi') AS suphe,
       count(*) FILTER (WHERE islem_turu='inceleme_sonucu') AS sonuc_sayisi
FROM public.cagri_karari k JOIN public.cagri c USING(cagri_id)
WHERE c.bolge_id=1 AND c.gonderim_id::text LIKE '00000006-0000-4000-8000-%';
