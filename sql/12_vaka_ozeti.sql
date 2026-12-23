-- Yalnızca 12. tablo. Yapay eğitim verisi, gerçek hasta bilgisi içermez.
BEGIN;
CREATE TABLE IF NOT EXISTS public.vaka_ozeti (
    vaka_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    olay_id bigint NOT NULL UNIQUE REFERENCES public.olay(olay_id),
    yapay_vaka_kodu text NOT NULL UNIQUE,
    kayit_zamani timestamptz NOT NULL,
    eslesme_dogrulama_zamani timestamptz,
    ornek_not text NOT NULL,
    CHECK (eslesme_dogrulama_zamani >= kayit_zamani)
);
DO $$
BEGIN
    LOCK TABLE public.vaka_ozeti IN SHARE ROW EXCLUSIVE MODE;
    IF EXISTS (SELECT FROM public.vaka_ozeti v JOIN public.olay o USING(olay_id)
               WHERE o.bolge_id=1) THEN
        RAISE NOTICE 'Mevcut Ankara kartları korundu. Yeni kayıt eklenmedi.';
        RETURN;
    END IF;
    WITH gorevler AS (
        SELECT g.olay_id,g.durum,g.atama_zamani,
               row_number() OVER (PARTITION BY g.durum ORDER BY g.gorevlendirme_id) AS n
        FROM public.gorevlendirme g JOIN public.olay o USING(olay_id)
        WHERE o.bolge_id=1 AND g.durum IN ('aktif','tamamlandi')
    )
    INSERT INTO public.vaka_ozeti
        (olay_id,yapay_vaka_kodu,kayit_zamani,eslesme_dogrulama_zamani,ornek_not)
    SELECT olay_id,'DEMO-ANK-'||olay_id,atama_zamani,
           CASE WHEN durum='tamamlandi' OR n<=10 THEN atama_zamani+interval '15 seconds' END,
           'Yapay vaka kartı. Olay konumu ve yaklaşım yönü kontrolü.'
    FROM gorevler WHERE durum='aktif' OR n<=210;

    IF (SELECT count(*)<>225 OR count(v.eslesme_dogrulama_zamani)<>220
        OR count(*) FILTER (WHERE g.durum='aktif')<>15
        FROM public.vaka_ozeti v JOIN public.olay o USING(olay_id)
        JOIN public.gorevlendirme g USING(olay_id) WHERE o.bolge_id=1) THEN
        RAISE EXCEPTION 'Beklenen 210 tamamlanmış ve 15 aktif görev kartı oluşmadı. 08 sonuçlarını kontrol edin.';
    END IF;
END $$;
COMMIT;

SELECT count(*) AS toplam_kart,
       count(DISTINCT v.olay_id) AS farkli_olay,
       count(v.eslesme_dogrulama_zamani) AS dogrulanan,
       count(*) FILTER (WHERE v.eslesme_dogrulama_zamani IS NULL) AS bekleyen,
       count(*) FILTER (WHERE o.durum='acik') AS acik_olay_karti,
       count(*) FILTER (WHERE o.durum='kapali') AS kapali_olay_karti
FROM public.vaka_ozeti v JOIN public.olay o USING(olay_id)
WHERE o.bolge_id=1;
