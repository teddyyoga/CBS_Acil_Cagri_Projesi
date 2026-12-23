# Acil çağrı eşleştirme ve ambulans rota simülasyonu

Hacettepe Üniversitesi · GMT 352 Coğrafi Bilgi Sistemleri · Aralık 2026

[İngilizce final raporu](Rapor/GMT352_Final_Report.pdf) · [Dosya rehberi](DOSYA_REHBERI.md) · [Diyagramlar](DIYAGRAMLAR.md) · [Ekran taslakları](TASARIM_TASLAGI.md) · [Tasarım ve gereksinimler](TASARIM_PLANI.md)

Ankara pilotunda 400 bildirim 300 ayrı olayla eşleştirildi. Birden fazla kişinin aynı olayı bildirebildiği bu senaryoda operatör, bildirim geçmişini koruyarak olay bağlantısını düzeltebilir. İkinci aşamada bir yol kapandığında ekibin kullanabileceği kayıtlı rotalar karşılaştırılır.

Yol geometrileri OpenStreetMap verisinden alınmıştır. Bildirimler, araç konumları, vaka kartları ve süreler eğitim amacıyla üretilmiştir. Sistem gerçek acil çağrı almaz.

## Bir yol kapandığında ne değişti?

Ankara’da 15 aktif görevin 14’ünde ilk rota açık kaldı. 292 numaralı görevde AMB-035 için ilk rota kapalı bir kesimden geçiyordu. Açık alternatif 1,929 km yerine 2,456 km uzunluğundaydı. Yol sınıflarına atanan hızlarla tahmini süre 3,69 dakikadan 3,80 dakikaya çıktı.

![Ankara'da ilk rota, kapalı kesim ve açık alternatif](Haritalar/Ankara_Alternatif_Rota_Analizi.png)

[Üç haritanın PDF ve PNG çıktıları](Haritalar/) · [Ankara ve Seattle pilotlarının karşılaştırması](Çıktılar/Analizler/21_pilot_karsilastirma.csv)

## Beş analiz

| Soru | Bulgu | Çıktı |
|---|---|---|
| [Hangi yedek araçlar yakın?](sql/27_yedek_ambulans.sql) | 15 açık olayın her biri için kuş uçuşu mesafeye göre üç aday bulundu. | [CSV](Çıktılar/Analizler/27_yedek_ambulans.csv) |
| [Kapanma süreyi nasıl etkiledi?](sql/28_kapanma_etkisi.sql) | Bir görevde açık alternatif yaklaşık 7 saniye ekledi. | [CSV](Çıktılar/Analizler/28_kapanma_etkisi.csv) |
| [Atamadan varışa ne kadar süre geçti?](sql/29_olay_turu_varis.sql) | Tamamlanmış 270 görevde ortalama ve medyan 12,42 dakika oldu. | [CSV](Çıktılar/Analizler/29_olay_turu_varis.csv) |
| [Olaylar nerede yoğunlaştı?](sql/30_olay_yogunlugu.sql) | 99 hücrenin 73’ünde olay vardı. SIM-083 hücresi 19 olayla ilk sıradaydı. | [CSV](Çıktılar/Analizler/30_olay_yogunlugu.csv) |
| [Kayıtlı erişim kararları kurallarla uyumlu mu?](sql/31_erisim_analizi.sql) | 220 izin ve 35 ret kararı simülasyon kurallarıyla eşleşti. | [CSV](Çıktılar/Analizler/31_erisim_analizi.csv) |

Seattle’da yönlü yol ağının karşılıklı erişilebilen en büyük bölümünden 100 nokta çifti seçildi. Ortalama rota uzunluğu 3,56 km, modelin hesapladığı ortalama süre 5,81 dakika oldu. Ankara’daki 12,42 dakika bağımsız üretilen görev zamanlarına dayanır. Bu iki süre şehirlerin performansını karşılaştırmak için kullanılamaz.

## Veri ve çalıştırma

- [Son kontrolde](Çıktılar/Kontroller/26_son_kontrol.csv) 13 ana tabloda 37.780 kayıt sayıldı. Bölge tablosu iki pilot alanı ve 198 analiz hücresini içerir. Seattle’ın 100 rota çıktısı ayrı tutulur.
- [Pilot yol katmanları](Veri/) QGIS’te doğrudan açılabilir. [QGIS projesi](Acil_Cagri_Simulasyonu.qgz) Ankara ambulans dağılımı düzenini içerir. Veritabanı katmanları için yerel PostGIS bağlantısı gerekir.
- PostgreSQL 17, PostGIS ve pgRouting kullanıldı. [SQL dosyaları](sql/) mevcut şemaya dayanır ve 06 ile başlar. Yerel veritabanı yedeği depoya dahil değildir. Boş veritabanını yalnızca bu dosyalardan kurmak mümkün değildir.
- [Bağımsız varış demosu](sql/varis_demo.sql) için PostgreSQL bağlantısı hazırken proje kökünde `psql -f sql/varis_demo.sql` çalıştırılabilir. Demo geçici tablolar kullanır.

Yol verileri © [OpenStreetMap katkıda bulunanlar](https://www.openstreetmap.org/copyright), ODbL 1.0. Geofabrik indirmeleri [Türkiye](https://download.geofabrik.de/europe/turkey.html) ve [Washington](https://download.geofabrik.de/north-america/us/washington.html).
