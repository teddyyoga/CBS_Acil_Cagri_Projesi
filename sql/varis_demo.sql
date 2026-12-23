\set ON_ERROR_STOP on
BEGIN;
-- Bağımsız rapor demosu. Geçici tablolar mevcut proje tablolarını değiştirmez.
CREATE TEMP TABLE bolge (
    bolge_id bigint PRIMARY KEY,
    sehir text NOT NULL,
    saat_dilimi text NOT NULL
);
CREATE TEMP TABLE olay (
    olay_id bigint PRIMARY KEY,
    bolge_id bigint NOT NULL REFERENCES bolge
);
CREATE TEMP TABLE gorevlendirme (
    gorevlendirme_id bigint PRIMARY KEY,
    olay_id bigint NOT NULL REFERENCES olay,
    atama_zamani timestamptz NOT NULL,
    varis_zamani timestamptz,
    durum text NOT NULL CHECK (durum IN ('ulasti', 'aktif', 'iptal')),
    CHECK (varis_zamani >= atama_zamani),
    CHECK ((durum = 'ulasti') = (varis_zamani IS NOT NULL))
);

INSERT INTO bolge VALUES
    (1, 'Ankara', 'Europe/Istanbul'),
    (2, 'Seattle', 'America/Los_Angeles');

INSERT INTO olay
SELECT n, CASE WHEN n <= 120 THEN 1 ELSE 2 END
FROM generate_series(1, 240) AS s(n);

WITH senaryo AS (
    SELECT olay_id, 1 + ((olay_id - 1) % 120) AS sira,
           timestamptz '2026-10-25 22:45:00+00'
               + (((olay_id - 1) % 120) * interval '11 hours') AS atama
    FROM olay
)
INSERT INTO gorevlendirme
SELECT olay_id, olay_id, atama,
       CASE WHEN sira % 5 <> 0
            THEN atama + ((4 + sira % 12) * interval '1 minute') END,
       CASE WHEN sira % 10 = 0 THEN 'iptal'
            WHEN sira % 5 = 0 THEN 'aktif'
            ELSE 'ulasti' END
FROM senaryo;

\ir varis_ozeti.sql

ROLLBACK;
