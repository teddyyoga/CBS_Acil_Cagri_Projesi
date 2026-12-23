-- 11. adım. Yalnız Ankara yol kapanmaları. 09c sonrasında çalıştırın.
BEGIN;
CREATE TABLE IF NOT EXISTS public.yol_kapanmasi (
    kapanma_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    kesim_id bigint NOT NULL REFERENCES public.yol_kesimi(kesim_id),
    baslangic timestamptz NOT NULL,
    bitis timestamptz NOT NULL CHECK (bitis>baslangic),
    durum text NOT NULL CHECK (durum IN ('kapali','belirsiz')),
    UNIQUE(kesim_id,baslangic)
);
DO $$
DECLARE
  an timestamptz;
  hedef bigint;
BEGIN
  LOCK TABLE public.yol_kapanmasi IN SHARE ROW EXCLUSIVE MODE;
  IF EXISTS (SELECT FROM public.yol_kapanmasi y JOIN public.yol_kesimi k USING(kesim_id) WHERE k.bolge_id=1)
  THEN RAISE NOTICE 'Ankara kayıtları korundu.'; RETURN; END IF;
  SELECT max(g.atama_zamani)+interval '2 minutes' INTO an
  FROM public.gorevlendirme g JOIN public.olay o USING(olay_id)
  WHERE g.durum='aktif' AND o.bolge_id=1;
    -- Birinci yola özgü bir kesim seç. Mümkünse başka rotaları etkilemesin.
    SELECT k.kesim_id INTO hedef
    FROM public.aday_rota r JOIN public.rota_kesimi k USING(rota_id)
    JOIN public.gorevlendirme g USING(gorevlendirme_id)
    JOIN public.aday_rota b ON b.gorevlendirme_id=r.gorevlendirme_id AND b.alternatif_no=2
    JOIN public.yol_kesimi y ON y.kesim_id=k.kesim_id WHERE y.bolge_id=1 AND r.alternatif_no=1 AND g.durum='aktif'
      AND NOT EXISTS (SELECT FROM public.rota_kesimi z WHERE z.rota_id=b.rota_id AND z.kesim_id=k.kesim_id)
    GROUP BY k.kesim_id ORDER BY count(DISTINCT r.rota_id),k.kesim_id LIMIT 1;
    IF hedef IS NULL THEN RAISE EXCEPTION '09c sonrası ilk rotaya özgü kesim bulunamadı'; END IF;
    INSERT INTO public.yol_kapanmasi(kesim_id,baslangic,bitis,durum)
    VALUES(hedef,an-interval '1 minute',an+interval '30 minutes','kapali');
    INSERT INTO public.yol_kapanmasi(kesim_id,baslangic,bitis,durum)
    SELECT kesim_id,t,t+interval '45 minutes','kapali'
    FROM (SELECT kesim_id,an-row_number() OVER(ORDER BY kesim_id)*interval '10 hours' AS t
          FROM public.yol_kesimi WHERE bolge_id=1 AND kesim_id<>hedef ORDER BY kesim_id LIMIT 199) s;
  IF (SELECT count(*) FROM public.yol_kapanmasi y JOIN public.yol_kesimi k USING(kesim_id) WHERE k.bolge_id=1)<>200
  THEN RAISE EXCEPTION '200 kapanma oluşturulamadı'; END IF;
END $$;
-- Sabit senaryo anında yalnız kayıtlı iki aday değerlendirilir. Yeni rota hesaplanmaz.
CREATE OR REPLACE VIEW public.ankara_kapanma_kontrol AS
WITH an AS (SELECT max(baslangic)+interval '1 minute' AS t FROM public.yol_kapanmasi y
            JOIN public.yol_kesimi k USING(kesim_id) WHERE k.bolge_id=1)
SELECT r.*,an.t AS senaryo_zamani,
       CASE WHEN x.kapali THEN 'kapali' WHEN x.belirsiz THEN 'dogrulama_gerekli'
            ELSE 'acik' END AS yol_durumu
FROM public.ankara_aktif_rotalar r CROSS JOIN an
CROSS JOIN LATERAL (
    SELECT bool_or(y.durum='kapali') AS kapali,bool_or(y.durum='belirsiz') AS belirsiz
    FROM public.rota_kesimi k JOIN public.yol_kapanmasi y USING(kesim_id)
    WHERE k.rota_id=r.rota_id AND an.t>=y.baslangic AND an.t<y.bitis
) x;
COMMIT;
WITH kontrol AS (
 SELECT gorev,ambulans_kodu,
 max(yol_durumu) FILTER(WHERE alternatif_no=1) AS ilk_rota,
 max(yol_durumu) FILTER(WHERE alternatif_no=2) AS ikinci_rota,
 min(alternatif_no) FILTER(WHERE yol_durumu='acik') AS uygun_rota
 FROM public.ankara_kapanma_kontrol GROUP BY gorev,ambulans_kodu
)
SELECT (SELECT count(*) FROM public.yol_kapanmasi y JOIN public.yol_kesimi k USING(kesim_id)
        WHERE k.bolge_id=1) AS toplam_kapanma, kontrol.*,
 CASE WHEN uygun_rota=2 THEN 'alternatif' WHEN uygun_rota=1 THEN 'ilk' ELSE 'acik_aday_yok' END AS sonuc
FROM kontrol ORDER BY uygun_rota DESC NULLS FIRST,gorev;
