-- QGIS için Ankara eğitim senaryosu. Her görünümde benzersiz alan id.
-- Kaynak tabloları ve kayıtlı rotaları değiştirmez.
BEGIN;
CREATE OR REPLACE VIEW public.h292_ilk_rota AS
SELECT rota_id AS id,gorev,ambulans_kodu,olay_id,km,tahmini_dk,yol_durumu,senaryo_zamani,
       geometri::geometry(LineString,4326) AS geom
FROM public.ankara_kapanma_kontrol WHERE gorev=292 AND alternatif_no=1;

CREATE OR REPLACE VIEW public.h292_alternatif AS
SELECT rota_id AS id,gorev,ambulans_kodu,olay_id,km,tahmini_dk,yol_durumu,senaryo_zamani,
       geometri::geometry(LineString,4326) AS geom
FROM public.ankara_kapanma_kontrol WHERE gorev=292 AND alternatif_no=2;

-- Kapanma tüm kaynak kesim için tanımlıdır. Tekrarlanan adımları çoğaltma.
CREATE OR REPLACE VIEW public.h292_kapali_yol AS
SELECT y.kesim_id AS id,y.yol_adi,y.geometri::geometry(LineString,4326) AS geom
FROM public.yol_kesimi y WHERE y.bolge_id=1 AND EXISTS (
    SELECT FROM public.h292_ilk_rota r
    JOIN public.rota_kesimi s ON s.rota_id=r.id
    JOIN public.yol_kapanmasi k ON k.kesim_id=s.kesim_id
    WHERE s.kesim_id=y.kesim_id AND k.durum='kapali'
      AND r.senaryo_zamani>=k.baslangic AND r.senaryo_zamani<k.bitis
);

CREATE OR REPLACE VIEW public.h292_ambulans AS
SELECT a.ambulans_id AS id,a.ambulans_kodu,a.mevcut_konum::geometry(Point,4326) AS geom
FROM public.gorevlendirme g JOIN public.ambulans a USING(ambulans_id)
WHERE g.gorevlendirme_id=292 AND a.bolge_id=1;

CREATE OR REPLACE VIEW public.h292_olay AS
SELECT o.olay_id AS id,o.olay_turu,o.dogrulanan_konum::geometry(Point,4326) AS geom
FROM public.gorevlendirme g JOIN public.olay o USING(olay_id)
WHERE g.gorevlendirme_id=292 AND o.bolge_id=1;
COMMIT;

SELECT (SELECT ambulans_kodu FROM public.h292_ambulans) AS ambulans,
       (SELECT id FROM public.h292_olay) AS olay,
       (SELECT yol_durumu FROM public.h292_ilk_rota) AS ilk_rota,
       (SELECT yol_durumu FROM public.h292_alternatif) AS alternatif,
       (SELECT count(*) FROM public.h292_kapali_yol) AS kapali_kesim;
