-- Ankara pilotu, yalnızca yapay bildirimler. Dosyanın tamamını çalıştırın.
-- Test UUID'sinin son 12 hanesi senaryo sırasıdır. Üretim kimliği değildir.
-- 001–300 ilk, 301–400 ek, 401–430 yanlış dokunma, 431–450 şüphe,
-- 451–470 bekleyen. İptal ve şüphe işlemleri sonraki karar geçmişine aittir.
DO $$
DECLARE
    kisiler bigint[];
BEGIN
    LOCK TABLE public.cagri IN SHARE ROW EXCLUSIVE MODE;
    IF EXISTS (SELECT 1 FROM public.cagri WHERE bolge_id=1) THEN
        RAISE NOTICE 'Bölge 1 için kayıt var. Hiçbir bildirim eklenmedi.';
        RETURN;
    END IF;
    SELECT array_agg(kullanici_id ORDER BY kullanici_id) INTO kisiler
    FROM public.kullanici WHERE rol='bildiren';
    IF coalesce(cardinality(kisiler),0) <> 240 OR
       (SELECT count(*) FROM public.olay WHERE bolge_id=1) <> 300 OR
       (SELECT count(*) FROM public.olay WHERE bolge_id=1 AND durum='acik') <> 15 OR
       NOT EXISTS (SELECT 1 FROM public.bolge WHERE bolge_id=1 AND sehir='Ankara') OR
       (SELECT count(*) FROM public.yol_kesimi WHERE bolge_id=1) < 70 THEN
        RAISE EXCEPTION 'Ankara, 240 bildiren, 300 olay (15 açık) ve en az 70 yol kesimi gerekli.';
    END IF;

    WITH olaylar AS (
        SELECT o.*, row_number() OVER (ORDER BY olay_id) AS s
        FROM public.olay o WHERE bolge_id=1
    ), yollar AS (
        SELECT row_number() OVER (ORDER BY kesim_id) AS s, geometri
        FROM public.yol_kesimi WHERE bolge_id=1 ORDER BY kesim_id LIMIT 70
    ), taslak AS (
        SELECT s AS n, olay_id, acilis_zamani - interval '45 seconds' AS t,
               dogrulanan_konum AS nokta,
               CASE WHEN durum='kapali' THEN 'kapali' ELSE 'bagli' END AS durum
        FROM olaylar
        UNION ALL
        SELECT s+300, olay_id, acilis_zamani + interval '20 seconds',
               dogrulanan_konum,
               CASE WHEN durum='kapali' THEN 'kapali' ELSE 'bagli' END
        FROM olaylar WHERE s<=100
        UNION ALL
        SELECT s+400, NULL::bigint,
               (SELECT max(acilis_zamani) FROM olaylar) - s * interval '10 seconds',
               CASE WHEN s<=60 THEN ST_LineInterpolatePoint(geometri,0.35) END,
               'acik'
        FROM yollar
    )
    INSERT INTO public.cagri
        (gonderim_id, bolge_id, bildiren_kullanici_id, bildirim_zamani,
         bildirilen_konum, konum_kesinligi, kimin_icin, kisa_aciklama,
         ek_bilgi_zamani, guncel_olay_id, durum)
    SELECT ('00000006-0000-4000-8000-' || lpad(n::text,12,'0'))::uuid,
           1, kisiler[1+((n-1)%240)::int], t, nokta,
           CASE WHEN nokta IS NULL THEN 'bilinmiyor'
                WHEN n>300 THEN 'yaklasik' ELSE 'kesin' END,
           CASE WHEN n<=300 THEN
               CASE n%4 WHEN 0 THEN 'kendim' WHEN 1 THEN 'baskasi'
                        WHEN 2 THEN 'belirtemiyorum' END
                WHEN n<=400 THEN 'baskasi' END,
           CASE WHEN n BETWEEN 301 AND 400 THEN 'Olayı ben de gördüm.' END,
           CASE WHEN n<=400 AND (n>300 OR n%4<>3) THEN t+interval '10 seconds' END,
           olay_id, durum
    FROM taslak ORDER BY n;

    IF (SELECT count(*) FROM public.cagri WHERE bolge_id=1) <> 470 THEN
        RAISE EXCEPTION '470 bildirim oluşmadı. Ekleme geri alındı.';
    END IF;
END $$;

WITH c AS (
    SELECT * FROM public.cagri WHERE bolge_id=1
), cift AS (
    SELECT guncel_olay_id FROM c WHERE guncel_olay_id IS NOT NULL
    GROUP BY guncel_olay_id
    HAVING count(*)=2 AND count(DISTINCT bildiren_kullanici_id)=2
)
SELECT count(*) AS toplam,
       count(DISTINCT gonderim_id) AS benzersiz_gonderim,
       count(guncel_olay_id) AS olayla_eslesen,
       count(DISTINCT guncel_olay_id) AS farkli_olay,
       (SELECT count(*) FROM cift) AS iki_kisiden_bildirim,
       count(*) FILTER (WHERE guncel_olay_id IS NULL) AS eslesmemis,
       count(*) FILTER (WHERE bildirilen_konum IS NULL) AS konumsuz
FROM c;
