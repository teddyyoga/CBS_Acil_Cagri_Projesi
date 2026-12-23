# Proje dosyaları

Ankara ve Seattle pilotları için hazırlanmış eğitim simülasyonu. Yol geometrileri OpenStreetMap verisinden alınmıştır. Olaylar, araç konumları ve süreler yapaydır.

## Nereden başlamalı?

1. [Haritalar](Haritalar/) klasöründe iki Ankara haritası ve bir Seattle haritası bulunur. PDF dosyaları baskı, PNG dosyaları ekran için hazırlanmıştır.
2. [Son kontrol](Çıktılar/Kontroller/26_son_kontrol.csv) 13 ana tabloda 37.780 kayıt gösterir. Bölge tablosundaki 200 kayıt iki pilot ve 198 yapay analiz hücresinden oluşur. Alt hücrelerde şehir adı için `bolge_hucreleri.ana_sehir` kullanılır.
3. [Tasarım rehberi](DIYAGRAMLAR.md) dört diyagrama ve düzenlenebilir Mermaid kaynaklarına bağlantı verir. [Ekran taslakları](TASARIM_TASLAGI.md) üç rolün işlemlerini gösterir.

## Sorgular ve sonuçlar

| Konu | SQL | CSV |
|---|---|---|
| Ankara ve Seattle yol ağları | [21](sql/21_pilot_karsilastirma.sql) | [İki pilot](Çıktılar/Analizler/21_pilot_karsilastirma.csv) |
| Kuş uçuşu mesafeye göre yedek araç adayları | [27](sql/27_yedek_ambulans.sql) | [45 aday kaydı](Çıktılar/Analizler/27_yedek_ambulans.csv) |
| Yol kapanmasının süreye etkisi | [28](sql/28_kapanma_etkisi.sql) | [15 görev](Çıktılar/Analizler/28_kapanma_etkisi.csv) |
| Olay türüne göre atamadan varışa geçen süre | [29](sql/29_olay_turu_varis.sql) | [7 tür ve genel özet](Çıktılar/Analizler/29_olay_turu_varis.csv) |
| Ankara pilotundaki olay yoğunluğu | [30](sql/30_olay_yogunlugu.sql) | [99 hücre](Çıktılar/Analizler/30_olay_yogunlugu.csv) |
| Vaka kartı erişim kararları | [31](sql/31_erisim_analizi.sql) | [255 denemenin özeti](Çıktılar/Analizler/31_erisim_analizi.csv) |

[Ek sorgu sonuçları](Çıktılar/Ek_Sorgular/) veri hazırlığı ve rota denemelerini belgeler. SQL 14, 22 ve 23 önceki aşamalara aittir. Güncel durum için [26 numaralı kontrolü](sql/26_son_kontrol.sql) kullanın.

## Yerel kurulum

- PostgreSQL 17, PostGIS ve pgRouting ile çalışıldı. Yerel `Veritabani_Yedegi/acil_cagri_db.backup` dosyasını pgAdmin üzerinden boş bir veritabanına geri yükleyin. Yedek ayrı bir test veritabanında geri yüklendi ve 26 numaralı kontrolde 13 tablo da geçti.
- SQL klasöründeki numaralı dosyalar 06 ile başlar. İlk tablolar ve veri yüklemeleri yedekte mevcuttur. Yedeği geri yükledikten sonra doğrudan 21 ve 26–31 sorguları çalıştırılabilir. Veri üretim dosyalarını yeniden çalıştırmak gerekmez.
- [QGIS projesi](Acil_Cagri_Simulasyonu.qgz) Ankara ambulans dağılımı düzenini içerir. PostGIS bağlantısını kendi ortamınızda tanımlayın. Haritalar klasöründeki diğer iki çıktı için bu dosyada ayrı baskı düzeni bulunmuyor.
- [Veri](Veri/) klasöründe iki pilotun WGS 84 yol katmanları vardır. Seattle GeoPackage dosyası ham pilot kesitini içerir. Son sınır ve yol sınıfları SQL 16–17 ile uygulanır.
- Yol verileri © OpenStreetMap katkıda bulunanlar, [ODbL](https://www.openstreetmap.org/copyright). Geofabrik kaynakları [Türkiye](https://download.geofabrik.de/europe/turkey.html) ve [Washington](https://download.geofabrik.de/north-america/us/washington.html).
