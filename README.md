# Acil Çağrıların Harita Üzerinde Eşleştirilmesi ve Ambulans Yönlendirme

GMT 352 Coğrafi Bilgi Sistemleri final projesi

## Problem ve amaç

Aynı acil olayı birden fazla kişi bildirebilir. Operatörün bu çağrıları ilişkilendirebilmesi, görevlendirilen ekibin güncel bildirimi görebilmesi ve bir yol kapanması durumunda alternatif güzergâhın değerlendirilebilmesi için bir CBS prototipi tasarlanacaktır.

Proje, BM Sürdürülebilir Kalkınma Amaçlarından **Amaç 3 – Sağlık ve Kaliteli Yaşam** ile ilişkilidir. Prototip, acil yardım ekibinin olay yerine erişimini ve yoldaki hazırlığını destekleyen bir iş akışını örnek verilerle inceleyecektir.

## Çalışma alanı ve veri kapsamı

Örnek çalışma alanı Beytepe Kampüsü ve yakın çevresidir. Model; kampüs sınırını, küçük bir yol ağını, örnek yol kapanmalarını, ambulans başlangıç noktalarını ve çağrı konumlarını kapsar. Beytepe poligonlarının çalışma alanı katmanı olarak kullanılması planlanmaktadır. Çağrı, ambulans, yol kapanması ve vaka özeti verileri yapay olarak üretilecektir. Rota karşılaştırması, önceden hazırlanmış aday güzergâhlar ve örnek seyahat süreleri üzerinden yapılacaktır.

## Paydaşlar

| Paydaş | Sistemin sunduğu işlev |
| --- | --- |
| Çağrı operatörü | Yeni bildirimi haritada görür, olası eşleşmeleri inceler, bildirimi bir olaya bağlar veya ayrı olay açar ve ekip atar. |
| Ambulans ekibi | Atandığı olayın konumunu, açık rota seçeneklerini, kısa vaka özetini ve örnek hazırlık listesini görür. |

## Gereksinimler

1. Sistem, yeni çağrı konumunu ve çevredeki açık olayları haritada göstermelidir.
2. Sistem, konum ve zaman yakınlığına göre olası eşleşmeleri operatöre sunmalıdır. Operatör çağrıyı mevcut olaya bağlayabilmeli veya ayrı olay açabilmelidir.
3. Bir olay kaydı birden fazla çağrıya bağlanabilmelidir. Her çağrının zamanı, konumu ve bildirilen ek bilgi kendi kaydında tutulmalıdır.
4. Sistem, kapalı yol kesiminden geçen aday rotaları işaretlemeli ve kullanılabilir rotaları örnek seyahat süresine göre sıralamalıdır.
5. Vaka özeti ve hazırlık listesi, örnek senaryoda görevlendirilen ekip tarafından görüntülenebilmelidir. Özet görüntüleme işlemi erişim kaydına yazılmalıdır.

## Demo senaryosu

Spor salonundaki bir olay için iki farklı bildirim gelir. Operatör benzer konum ve zamanda gelen bu çağrıları inceleyip aynı olaya bağlar. Yakındaki ayrı bir çağrıyı bağımsız olay olarak açar. İlk aday rota kapalı bir yol kesiminden geçtiği için ekip açık alternatif güzergâhı görür. Ekip ekranında kısa bir yapay vaka özeti ve örnek hazırlık listesi de açılır.

## Hukuki ve etik tasarım

Proje eğitim amaçlıdır. Çağrı ve sağlık kayıtları tamamen yapay olarak hazırlanacaktır. Vaka özeti, örnek olayın anlaşılması için gereken sınırlı alanları içerir. Veri setlerinin kaynakları ve kullanım koşulları, veriler projeye eklenmeden önce kaydedilecektir. Konum ve zaman eşleşmesi, operatörün incelemesi için bir öneridir. Çağrıları ilişkilendirme ve ekip atama kararını operatör verir.

## Çalışma takvimi

| Tarih | Çıktı |
| --- | --- |
| 8 Aralık | Aktif GitHub deposu, BM amacı, problem tanımı, çalışma kapsamı, hukuki ve etik değerlendirme, gereksinimler |
| 15 Aralık | En az beş varlık içeren ER diyagramı ile kullanım senaryosu, sıralama ve durum makinesi diyagramları |
| 22 Aralık | GeoPackage ile Shapefile karşılaştırması, QGIS DB Manager üzerinden PostGIS’e aktarım, en az 200 yapay kayıt ve kullanım senaryolarını destekleyen en az beş sorgu |
| 27 Aralık 23.59 | En fazla 10 sayfalık final raporunun Hadi’ye yüklenmesi |

GitHub depo bağlantısı, uzak depo oluşturulduğunda eklenecektir.
