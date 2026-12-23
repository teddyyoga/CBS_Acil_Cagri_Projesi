-- Rapor sözleşmesi: bolge(bolge_id, sehir, saat_dilimi),
-- olay(olay_id, bolge_id), gorevlendirme(gorevlendirme_id, olay_id,
-- atama_zamani timestamptz, varis_zamani timestamptz, durum).
-- Atama ve varış saatleri senaryo kayıtlarıdır.
WITH atamalar AS (
    SELECT b.bolge_id, b.sehir,
           g.atama_zamani AT TIME ZONE b.saat_dilimi AS yerel_atama,
           g.durum,
           CASE WHEN g.durum <> 'iptal' AND g.varis_zamani >= g.atama_zamani
                THEN EXTRACT(EPOCH FROM (g.varis_zamani - g.atama_zamani)) / 60
           END AS varis_dakika
    FROM gorevlendirme AS g
    JOIN olay AS o ON o.olay_id = g.olay_id
    JOIN bolge AS b ON b.bolge_id = o.bolge_id
)
SELECT bolge_id, sehir, p.donem,
       date_trunc(p.birim, yerel_atama)::date AS donem_baslangici,
       COUNT(*) AS atama_sayisi,
       COUNT(varis_dakika) AS varis_sayisi,
       COUNT(*) FILTER (WHERE durum = 'iptal') AS iptal_sayisi,
       COUNT(*) FILTER (WHERE durum <> 'iptal' AND varis_dakika IS NULL) AS varis_kaydi_yok,
       ROUND(AVG(varis_dakika), 2) AS ortalama_dakika,
       ROUND((percentile_cont(0.5) WITHIN GROUP (ORDER BY varis_dakika))::numeric, 2)
           AS medyan_dakika
FROM atamalar
CROSS JOIN (VALUES ('Günlük','day'), ('Haftalık','week'), ('Aylık','month'))
    AS p(donem, birim)
GROUP BY bolge_id, sehir, p.donem, p.birim, date_trunc(p.birim, yerel_atama)
ORDER BY bolge_id, CASE p.birim WHEN 'day' THEN 1 WHEN 'week' THEN 2 ELSE 3 END,
         donem_baslangici;
