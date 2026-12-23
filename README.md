# Acil Çağrı Eşleştirme ve Ambulans Rota Simülasyonu

Hacettepe Üniversitesi · GMT 352 Coğrafi Bilgi Sistemleri · Aralık 2026

**[Rapor](Rapor/GMT352_Final_Report.pdf)** · [Dosya rehberi](DOSYA_REHBERI.md) · [Haritalar](Haritalar/) · [SQL](sql/) · [Analiz sonuçları](Çıktılar/Analizler/) · [Diyagramlar](DIYAGRAMLAR.md) · [Ekran taslakları](TASARIM_TASLAGI.md)

Ankara pilotunda 470 bildirimin 400’ü 300 ayrı olayla ilişkilendirildi. Aynı olaya ait bildirimler tek bir görev üzerinden izlenebilirken her bildirimin kendi kaydı korundu. Yol kapanması denemesinde 15 aktif görevin birinde alternatif güzergâh gerekti. Seattle pilotunda ise aynı yön ve hız kurallarıyla 100 örnek yolculuk hesaplandı.

> **Eğitim simülasyonu.** Yol geometrileri OpenStreetMap kaynaklıdır. Çağrı, ambulans, süre ve vaka kayıtları yapaydır. Ekranlar tasarım maketidir. Sistem gerçek acil çağrı almaz.

## 1. Problem, amaç ve başarı tanımı

Kullanıcı uygulamadaki **Acil Bildirim Gönder** düğmesine bir kez dokunarak operatör paneline dijital bildirim iletir. Buradaki çağrı, uygulama üzerinden oluşturulan bildirim kaydıdır. Aynı olayı birden fazla kişi bildirebilir. Birbirine yakın iki bildirim aynı olaya ait olabileceği gibi farklı acil durumları da anlatabilir. Ayrıca bir yol kapanması, ekibin kullanabileceği güzergâhları değiştirebilir.

Bu proje iki soruyu inceler:

1. Bir operatör, yeni bildirim için konum ve zaman bakımından yakın açık olayları nasıl bulabilir ve yanlış eşleştirmeyi nasıl düzeltebilir?
2. Bir olay için hazırlanan aday güzergâhların hangileri belirli bir saatte kullanılabilir ve bunların tahmini süreleri nasıl karşılaştırılır?

Başarı, yapay test durumlarında çağrı kayıtlarının korunması, operatör kararlarının izlenebilmesi ve kapalı kesim kullanan rotaların uygun seçenekler arasına girmemesiyle ölçülür. Sonuçlar test verisi üzerindeki davranışı gösterir. Gerçek müdahale sürelerine ilişkin sonuç çıkarmak için ayrı bir saha değerlendirmesi gerekir.

Proje **BM Amaç 3 – Sağlık ve Kaliteli Yaşam** kapsamında sağlık hizmetlerine erişimi inceler. Ankara’da seçili bir yol kapandığında 15 görevin kaçında en az bir açık rota kaldığını ölçtük. Sonuç 15/15 oldu. Bu yerel deneme, nüfus ve hizmet kullanımı verisi gerektiren [BM 3.8.1 temel sağlık hizmetleri kapsamı göstergesini](https://unstats.un.org/sdgs/metadata/files/Metadata-03-08-01.pdf) ölçmez.

## 2. Çalışma alanı ve proje sınırları

Ankara’da bildirimden ekip atamasına ve vaka kartı erişimine kadar tüm süreç modellendi. Seattle’da yol ağı kurulumu ve rota hesabı sınandı. Karşılaştırma, iki şehirde seçilmiş yaklaşık 37 km² büyüklüğündeki alanlarla sınırlıdır.

| Pilot ölçüsü | Ankara | Seattle |
|---|---:|---:|
| Alan (km²) | 37,22 | 37,24 |
| Yol kesimi | 2.175 | 4.854 |
| Yol uzunluğu (km) | 416,88 | 499,41 |
| Yol yoğunluğu (km/km²) | 11,20 | 13,41 |
| Tek yönlü yolların uzunluk payı | %54,14 | %15,62 |
| Hız sınırı kayıtlı kesim oranı | %4,69 | %99,24 |
| Ağ düğümü | 12.431 | 26.049 |
| Ağ kenarı | 13.684 | 28.067 |

Seattle pilotunda kilometrekare başına yaklaşık %20 daha fazla yol uzunluğu düşüyor. Kesim sayısı, kaynak çizgilerin nasıl bölündüğünden de etkilenir. Alan hesabına su yüzeyleri dahildir. Ankara’daki hız sınırı eksikleri nedeniyle bu pilotta süreler yol sınıfına verilen örnek hızlara daha fazla bağlıdır.

[Karşılaştırma sorgusu](sql/21_pilot_karsilastirma.sql) · [Sonuç tablosu](Çıktılar/Analizler/21_pilot_karsilastirma.csv)

- **Rota modeli:** Küçük bir ağda hazırlanmış bağlantılı aday güzergâhlar karşılaştırılır. Süreler senaryo girdisidir. Tüm ağ için en hızlı rotayı bulma iddiası kapsam dışıdır.
- **Vaka kartı:** Özgün ekip hazırlığı fikrini göstermek için kısa, isteğe bağlı bir ekran. Kartta yapay bir vaka kodu, operatörün örnek notu, kayıt zamanı ve ekipçe onaylanabilir genel hazırlık listesi bulunabilir.
- **Uygulama sınırı:** 112 ve e-Nabız bağlantısı, gerçek konum takibi, telefon görüşmesi ve ses kaydı, tam sağlık geçmişi, tahlil sonuçları, canlı trafik, çağrı sahibinin puanlanması, otomatik ekip atama, teşhis ve tedavi önerileri kapsam dışıdır.

![Ankara pilotunda ambulansların görev ve müsaitlik durumlarına göre dağılımı](Haritalar/Ankara%20Pilot%20Bölgesi%20Ambulans%20Dağılımı.png)

## 3. Paydaşlar, yetkiler ve ekranlar

| Paydaş | Erişim ve karar |
| --- | --- |
| Bildirim gönderen kullanıcı | Uygulama üzerinden tek tuşla bildirim gönderir. Gönderim durumunu görür ve kayıt onayından sonra isteğe bağlı olarak açıklama veya olay konumu ekler. |
| Çağrı operatörü | Bildirimi ve haritadaki aday olayları görür. Olayla ilişkilendirir, ayrı olay açar, düzeltir veya ek bilgiyi kaydeder. Ekip görevlendirme kararı operatöre aittir. |
| Görevlendirilen ekip | Kendi aktif atamasının olay konumunu, konumun kesinliğini, rota durumunu ve varsa yapay vaka kartını görür. |
| Eğitmen veya demo izleyicisi | Yalnızca örnek haritaları, yapay verileri ve proje belgelerini inceler. |
| Veri hazırlayan proje ekibi | Yapay kayıt üretir, veri kaynaklarını ve izinleri belgelendirir, testleri çalıştırır. |

Kullanıcı ekranında simülasyon etiketi, **Acil Bildirim Gönder** düğmesi ve gönderim durumu bulunur. İlk onaydan sonra kullanıcı açıklama ve konum ekleyebilir veya formu geçebilir. Operatör ekranında çağrı listesi, harita ve eşleşme paneli bulunur. Olası eşleşme, mesafe ve zaman farkıyla açıklanır. Ekip ekranında olay noktası, rota seçenekleri, yaklaşım yönü ve varsa vaka kartı bulunur. Belirsizlikler metinle de gösterilir. Renk tek başına anlam taşımaz. Ekran maketinde gösterilen rol ayrımı, çalışan bir uygulamaya dönüşürse veri erişimi katmanında da uygulanır.

[Üç ekran maketi ve tasarım gerekçeleri](TASARIM_TASLAGI.md) · [Dört diyagramın görsel rehberi](DIYAGRAMLAR.md)

## 4. İş akışı ve karar kuralları

Aşağıdaki kurallar kullanıcı arayüzü ve veritabanı için hedeflenen davranışları tanımlar. Bölüm 7’de, SQL sorgularıyla sınanan davranışlar ve elde edilen sonuçlar yer alır.

1. **Uygulamadan tek tuşla bildir.** Düğmeye dokunulduğunda uygulama bir gönderim kimliği üretir. Sistem kayıt zamanını ekler ve bildirimi operatörün kuyruğuna alır. Demo önceden hazırlanmış konumları kullanır. Bildirenin cihaz konumu olay konumundan farklı olabilir. Olay konumu bilinmiyorsa bildirim yine kaydedilir ve konum eksik olarak işaretlenir. Uygulama sunucu onayından sonra “Bildirim alındı” gösterir. Bağlantı kesilirse gönderimin doğrulanamadığını belirtir ve aynı kimlikle yeniden denemeye izin verir.
   - **İsteğe bağlı ek bilgi.** Sunucu onayından sonra “Kimin için?” (Kendim için / Başka biri için / Belirtemiyorum) ve “Ne oldu?” alanları açılır. Kullanıcı kısa bir açıklama veya olay konumu ekleyebilir ya da ekranı geçebilir. İlk bildirim ve operatör incelemesi bu alanları beklemez. Yalnızca bildirimin sahibi olan oturum, açık durumdaki kendi bildirimini güncelleyebilir. Ek bilgi kaydı ayrı onaylanır, aynı bildirimde zaman ve kullanıcı beyanı etiketiyle operatöre görünür. Onay alınamazsa ilk kayıt korunur. Olay kapandığında ek bilgi düzenlemesi kapanır. Demoda gerçek hasta kimliği veya sağlık geçmişi girilmez. “Bildirim alındı” ilk kaydın onayıdır. Ekip durumunu ayrıca operatör belirler.
2. **Aday olayları bul.** Örnek başlangıç parametreleri 100 metre ve 5 dakikadır. Eşikler senaryo testine aittir ve sonuçlarla birlikte kaydedilir. Yalnızca açık olaylar adaydır. Zaman karşılaştırması olayın son bildiriminin kayıt zamanına göre yapılır. Olay türü ve konum kesinliği operatöre bağlam sağlar. Eksik konumda çağrı kaydı korunur ve operatör incelemesi devam eder. Sonradan konum eklenirse operatör aday aramasını yenileyebilir. Kullanıcının bildirdiği konum, doğrulanmış olay konumunu, mevcut bağlantıyı veya atamayı otomatik değiştirmez.
3. **Kararı operatöre bırak.** Operatör çağrıyı açık olaya bağlayabilir, yeni olay açabilir veya incelemede tutabilir. Aynı kişi tekrar bildirim yaparsa yeni bilgi eklenebilir. Sonradan yanlış bağlantı saptanırsa ilişki düzeltilir, önceki karar ve gerekçe geçmişte tutulur. Yakınlık tek başına asılsız ihbar, düşük öncelik veya çağrı reddi gerekçesi olamaz.
   - **Yanlışlıkla gönderim.** Kullanıcı, onaylanmış ve açık olan kendi bildirimi için **Yanlışlıkla gönderdim** seçeneğini onaylayabilir. Talep aynı bildirime eklenir ve operatör kuyruğunda işaretlenir. **İptal talebi iletildi** mesajı, talebin kayda alındığını bildirir. Operatör, bildirimi açık tutabilir veya gerekçesiyle kapatabilir. Aktif görevlendirme ve aynı olaya ait diğer bildirimler ayrı değerlendirilir.
   - **Şüpheli bildirim incelemesi.** Operatör elindeki somut tutarsızlığı gerekçesiyle kayda alır. İnceleme sonucu **doğrulanamadı**, **yanlışlıkla gönderildi** veya yapay senaryoda açık kanıt varsa **kasıtlı asılsız olduğu belirlendi** olabilir. İnceleme kaydı çağrıyı kapatmaz, önceliğini düşürmez veya sonraki bildirimleri engellemez.
4. **Atamayı ve rotayı değerlendir.** Sorgu müsait ambulans adaylarını listeler. Kuş uçuşu yakınlığı bir ön eleme ölçütüdür. Operatör seçimi sonrası yalnızca seçilen ambulans ve olaya ait, doğru yönde bağlanan aday rotalar karşılaştırılır. Senaryo anındaki kapanmalar uygulanır. Kapanma durumu bilinmeyen rota doğrulama gerektirir. Açık aday yoksa bu sonuç açıkça gösterilir.
5. **Ekip bilgilerini göster.** Ekip, operatörün görev için paylaştığı kısa olay özetini görür. Vaka kartı yalnızca aktif atamaya bağlı ve örnek hasta eşleşmesi doğrulanmışsa açılır. Bildiren kişi hasta olarak varsayılmaz. Kartın bulunmaması çağrı ve rota akışını durdurmaz. Kart görüntüleme ve atama değişiklikleri kayda alınır.

## 5. Veri modeli ve bütünlük

[Son kontrol](sql/26_son_kontrol.sql) 13 ana tabloda **37.780 kayıt** saydı. [Kontrol çıktısında](Çıktılar/Kontroller/26_son_kontrol.csv) bütün tablolar için anahtar kontrolleri geçti ve denetlenen kurallara göre tutarsız satır bulunmadı.

| Varlık | Tablo | Kayıt | İşlev ve ilişki |
|---|---|---:|---|
| Çalışma Bölgesi | `bolge` | 200 | Ülke, şehir, IANA saat dilimi ve pilot sınırı. Bildirim, olay, ambulans ve yol kesimi bir bölgeye bağlıdır. |
| Kullanıcı | `kullanici` | 300 | Yapay kullanıcı kodu ve rol. Bildirim sahibi, karar sahibi ve vaka kartı erişim kaydı bu varlığa bağlanır. |
| Çağrı | `cagri` | 470 | Benzersiz gönderim kimliği, yapay bildiren kullanıcı bağlantısı, bildirim zamanı, bildirilen olay noktası, konum kesinliği, isteğe bağlı kişi seçeneği, açıklama ve ek bilgi zamanı. Değerlendirme öncesinde olay bağlantısı boş olabilir. |
| Olay | `olay` | 300 | Operatörce doğrulanan olay noktası, türü, açılış zamanı, durumu ve ekiple paylaşılabilecek kısa olay özeti. Bir olaya birden fazla çağrı bağlanabilir. |
| Çağrı Kararı | `cagri_karari` | 500 | Bağlama, ayırma, iptal talebi, operatörün iptal kararı ve asılsız bildirim incelemesi aynı çağrının geçmişinde tutulur. Kayıt türü, işlem rolü ve örnek kimliği, zaman, gerekçe ve varsa sonuç ayrı alanlardır. Olay bağlantısı değişmediyse önceki ve yeni olay alanları boş kalabilir. |
| Ambulans | `ambulans` | 200 | Senaryodaki konum, konum zamanı ve müsaitlik durumu. |
| Görevlendirme | `gorevlendirme` | 300 | Olay, ambulans, sorumlu ekip kullanıcısı, atama zamanı, varsa varış zamanı ve görev durumu. Bir ambulansın aynı anda birden fazla aktif ataması oluşması engellenir. |
| Yol Kesimi | `yol_kesimi` | 7.029 | Çizgi geometrisi, bağlantı uçları, geçiş yönü ve örnek süre. |
| Yol Kapanması | `yol_kapanmasi` | 200 | Yol kesimi ve başlangıç/bitiş zamanı. Kapanmalar başlangıç dâhil, bitiş hariç olarak sorgulanır. |
| Aday Rota | `aday_rota` | 200 | Belirli bir görevlendirmeye ait başlangıçtan olay yerine uzanan örnek güzergâh. Bir atamanın birden fazla adayı olabilir. |
| Rota Kesimi | `rota_kesimi` | 27.601 | Rotanın yol kesimlerini geçiş sırasıyla ve yönüyle bağlar. |
| Vaka Özeti | `vaka_ozeti` | 225 | Olaya bağlı isteğe bağlı yapay vaka kartı. |
| Erişim Kaydı | `erisim_kaydi` | 255 | Vaka kartı görüntüleme girişiminin rolü, zamanı ve sonucu. Sağlık içeriği burada tekrarlanmaz. |

- Bölge kayıtları iki ana pilot ve [198 yapay analiz hücresinden](sql/24_bolge_hucreleri.sql) oluşur. Hücrelerin bağlı olduğu şehir için `bolge_hucreleri.ana_sehir` kullanılır.
- Ankara’daki 200 aday rotanın 30’u aktif görevlere aittir. [Diğer 170 rota](sql/25_aday_rota.sql), tamamlanmış görevler için araçların simülasyondaki mevcut konumlarından yeniden hesaplandı. Geçmiş seyahatleri temsil etmez.
- Seattle’ın [100 rotası](sql/20_seattle_rotalar.sql) ayrı bir çıktı tablosundadır ve ana tablo toplamına dahil değildir.

### İlişkiler ve tasarım kuralları

Yabancı anahtarlar, zorunlu alanlar ve durum kısıtları şemada tanımlanır. Bir çağrının en fazla bir güncel olay bağlantısı olur ve gönderim kimliği benzersizdir. Bağlantı değişikliği ile karar kaydı tek işlemde yazılır. Aynı oturumdan aynı gönderim kimliğiyle yapılan ilk gönderim tekrarı mevcut kaydı döndürür. Gönderim kimliği tek başına düzenleme yetkisi sağlamaz. Ek bilgi güncellemesi sahiplik ve açık durum kontrollerinden sonra mevcut kayda yazılır. Alan boşluğu ile açıkça “Belirtemiyorum” seçilmesi ayrı saklanır. Kullanıcının bilinçli olarak başlattığı yeni bildirim yeni bir kimlik alır. Ayrı kişilerce yapılan farklı bildirimlerin her biri korunur. İptal talebi sadece sahiplik ve açık durum denetiminden sonra yazılır. Yinelenen talep aynı bekleyen kayda karşılık gelir. Operatör kararı ile bildirim durumunun değişmesi gerekiyorsa birlikte kaydedilir. Açık, bağlı ve kapalı yaşam döngüsü durumları inceleme sonucundan bağımsızdır. Yol kesimi süreleri pozitif olmalı ve rota kesimleri birbirine bağlanmalıdır. Eksik veya eski konum, kapanma ve müsaitlik bilgisinin etkisi örneklerde ayrıca gösterilir.

[ER diyagramı](assets/diyagram/ER_CAGRI_OLAY.svg) · [Kullanım senaryosu](assets/diyagram/USE_CASE_ACIL_CAGRI.svg) · [Durum makinesi](assets/diyagram/STATE_MACHINE_DURUMLAR.svg) · [Sıralama diyagramı](assets/diyagram/SEQUENCE_CAGRI_ROTA.svg)

## 6. Veri hazırlama ve CBS yöntemi

**Kaynak ve aktarım.** Geofabrik’in [Türkiye](https://download.geofabrik.de/europe/turkey.html) ve [Washington](https://download.geofabrik.de/north-america/us/washington.html) arşivlerinden pilot alanların yol çizgileri QGIS ile çıkarıldı. [GeoPackage dosyaları](Veri/) WGS 84 (EPSG:4326) sisteminde saklandı ve QGIS DB Manager ile PostGIS’e aktarıldı. Geometri tipi, kayıt sayısı ve pilot sınırları kontrol edildi. Seçilen 7.029 kesimin tamamı kendi pilotu içinde kaldı.

**GeoPackage ve Shapefile.** GeoPackage geometriyi, öznitelikleri ve koordinat sistemi bilgilerini tek bir SQLite dosyasında tutar. Bir dosyada birden çok katman saklanabilir. Shapefile katmanını taşırken .shp, .shx ve .dbf dosyalarını birlikte korumak gerekir. Geleneksel DBF alan adlarındaki 10 karakter sınırı da uzun sütun adlarını kısaltabilir. Bu projede GeoPackage kullanımı pilot katmanlarının aktarımını kolaylaştırdı.

**Ağ ve süre.** [Ankara](sql/09a_yol_agi.sql) ve [Seattle](sql/18_seattle_yol_agi.sql) yol çizgileri kayıtlı köşelerden bölündü. Ortak koordinattaki uçlar bağlandı. Çizgilerin haritada kesişmesi tek başına bağlantı oluşturmaz. Uzunluklar metre cinsinden hesaplandı. Yol yönüne aykırı geçişler devre dışı bırakıldı.

`Süre (saniye) = 3,6 × uzunluk (metre) / simülasyon hızı (km/sa)`

Hız sınırı biliniyorsa yol sınıfının örnek hızı bu sınırı aşmaz. Canlı trafik ve dönüş yasakları hesaba katılmadı. Ankara’da araç ve olay noktalarının bulunduğu kenarlar o noktalardan bölündü. [İki aday yol](sql/09c_aday_rotalar.sql) hesaplandıktan sonra [kapanma aralıkları](sql/11_yol_kapanmasi.sql) senaryo anına göre kontrol edildi.

## 7. PostGIS sorguları ve değerlendirme

### Uygulanan beş analiz

| Soru | Bulgu | Çıktı |
|---|---|---|
| [Hangi yedek araçlar yakın?](sql/27_yedek_ambulans.sql) | 15 açık olayın her biri için kuş uçuşu mesafeye göre üç aday bulundu. | [CSV](Çıktılar/Analizler/27_yedek_ambulans.csv) |
| [Kapanma süreyi nasıl etkiledi?](sql/28_kapanma_etkisi.sql) | Bir görevde açık alternatif yaklaşık 7 saniye ekledi. | [CSV](Çıktılar/Analizler/28_kapanma_etkisi.csv) |
| [Atamadan varışa ne kadar süre geçti?](sql/29_olay_turu_varis.sql) | Tamamlanmış 270 görevde ortalama ve medyan 12,42 dakika oldu. | [CSV](Çıktılar/Analizler/29_olay_turu_varis.csv) |
| [Olaylar nerede yoğunlaştı?](sql/30_olay_yogunlugu.sql) | 99 hücrenin 73’ünde olay vardı. SIM-083 hücresi 19 olayla ilk sıradaydı. | [CSV](Çıktılar/Analizler/30_olay_yogunlugu.csv) |
| [Kayıtlı erişim kararları kurallarla uyumlu mu?](sql/31_erisim_analizi.sql) | 220 izin ve 35 ret kararı simülasyon kurallarıyla eşleşti. | [CSV](Çıktılar/Analizler/31_erisim_analizi.csv) |

**1. Yedek araçlar.** 286 numaralı olayda AMB-011 kuş uçuşu 219,6 m, AMB-020 ise 228,3 m uzaklıktaydı. 8,7 metrelik fark tek yön kısıtlarının etkisini göstermez. Bu nedenle sıralama yalnızca ön eleme için kullanılır. Aynı araç birden fazla listede yer alabilir.

**2. Yol kapanması.** 292 numaralı görevde AMB-035’in ilk rotası kapalı bir kesimden geçiyordu. Alternatif rota mesafeyi 1,929 km’den 2,456 km’ye, tahmini süreyi 3,69 dakikadan 3,80 dakikaya çıkardı. Mesafe yaklaşık %27 artarken süre yalnızca %3 arttı. Fark, kesimlere atanan simülasyon hızlarından kaynaklanıyor.

![292 numaralı görevde kapalı kesim ve alternatif güzergâh](Haritalar/Ankara_Alternatif_Rota_Analizi.png)

**3. Varış süreleri.** 300 görevin 15’i aktif, 15’i iptal edilmişti. Tamamlanan görevlerde en yüksek ortalama bayılma (13,65 dk), en düşük ortalama yaralanma (11,14 dk) grubundaydı. Yapay zamanlar rota hesabından bağımsız üretildiği için farklar tıbbi öncelik veya gerçek ekip performansı hakkında sonuç vermez.

**4. Mekânsal dağılım.** Ankara’daki 300 olayın her biri tek hücreye atandı. Ortak sınırda küçük bölge kimliği seçildi. SIM-083, SIM-084 ve SIM-048 toplam 46 olayı (%15,3) içerdi. 26 hücrede olay yoktu. Gerçek istasyon planlaması için nüfus ve gözlenmiş talep verileri gerekir.

**5. Vaka kartı erişimleri.** 225 kart için 255 deneme kaydedildi. Retlerin 15’i görev zamanı dışında, 15’i yetkisiz kullanıcıdan, 5’i eşleşme doğrulanmadan gelen isteklerdi. Denetim kayıtlı kararların kurallarla tutarlılığını ölçer. Doğrudan veritabanı erişimini engelleyen bir güvenlik testi değildir.

### Seattle rota denemesi

[Senaryo sorgusu](sql/19_seattle_senaryo.sql) yönlü ağın karşılıklı erişilebilen en büyük parçasından 200 ayrı düğüm seçip 100 çift oluşturdu. Dijkstra algoritması tüm çiftler için yol buldu. Rotalar 0,224–8,348 km arasında değişti. Ortalama uzunluk 3,56 km, tahmini süre 5,81 dakikaydı.

![Seattle pilotunda 100 rotanın tahmini süre sınıfları](Haritalar/Seattle%20Pilot%20Bölgesi%20–%20Ambulans%20Rota%20Simülasyonu.png)

Yeşil kısa, kırmızı uzun süreleri gösterir. Noktalar bağlantılı bir alandan seçildiğinden sonuç tüm şehir için erişim garantisi vermez. Seattle’ın ağ tahminiyle Ankara’nın yapay atama ve varış kayıtları farklı ölçümlerdir.

### Tasarımda öngörülen sorgular ve ek kontroller

| Sorgu | Çıktı ve değerlendirme |
| --- | --- |
| S1 · Aday olaylar | Bildirilen konumu olan çağrıya yakın açık olaylar. Uzaklık, zaman farkı ve konum kesinliği birlikte gösterilir. Konum sonradan gelirse sorgu yeniden çalıştırılabilir. |
| S2 · Olayın bildirimleri | Olayla ilişkili çağrılar, son karar, varsa iptal talebi veya inceleme sonucu, güncel ek bilgi ve güncellenme zamanı. Özet, görevle ilgili minimum alanlarla sınırlıdır. |
| S3 · Ambulans adayları | Müsait örnek ambulansların olay noktasına mesafe sırası ve konum verisinin zamanı. |
| S4 · Kapanmadan etkilenen rotalar | Senaryo anında kapalı olan veya durumu belirsiz kesimleri kullanan adaylar ve nedenleri. |
| S5 · Kullanılabilir rotalar | Geçerli ve açık adayların tahmini süre sırası; hiçbir açık aday yoksa açıklamalı sonuç. |
| S6 · Varış süresi raporu | Pilot bölgenin yerel saatine göre günlük, haftalık ve aylık atama, varış, iptal ve varış kaydı bulunmayan görev sayıları. Geçerli varışlar için ortalama ve medyan süre. [SQL](sql/varis_ozeti.sql) |

Eşleştirme doğruluğunu değerlendirmek için aynı olaya ve ayrı olaylara ait olduğu önceden bilinen çiftlerde doğru, fazla ve kaçırılan adayların sayılması gerekir. Bu ölçüm açık bir değerlendirme konusudur. Rota karşılaştırmasında ise açık seçenekler önce süreye, eşitlikte alternatif numarasına göre sıralandı.

**Varış verisi.** Bir Görevlendirme satırı bir ambulans atamasını temsil eder. Sistem atama anını kaydeder. Görevli ekip, senaryoda olay yerine geldiğinde varış zamanını kaydeder. İki zaman `timestamptz` olarak tutulur. Varış zamanı ilk başarılı kayıtla sabitlenir ve atama zamanından önce olamaz. Süre, **varış zamanı − atama zamanı** farkından dakika olarak hesaplanır. Aday rotanın tahmini süresi ayrı bir ölçüdür.

Rapor günü, haftası ve ayı atamanın pilot bölgedeki yerel saatine göre belirlenir. Ankara için `Europe/Istanbul`, Seattle için `America/Los_Angeles` kullanılır. Hafta pazartesi başlar. İptal edilen ve geçerli varış kaydı bulunmayan görevler ayrı sayılır, süre ortalamasına ve medyana girmez. Bir olaya iki ambulans atanırsa raporda iki atama sayılır. İlk bildirimden ilk varışa kadar geçen süre farklı bir olay ölçüsüdür ve bu rapora karıştırılmaz. [PostgreSQL zaman işlevleri](https://www.postgresql.org/docs/current/functions-datetime.html)

**Çalıştırılabilir deneme.** [Yapay varış veri seti](sql/varis_demo.sql) geçici tablolarda 240 atama üretir ve raporu çalıştırır. PostgreSQL bağlantısı hazırken proje kökünde `psql -f sql/varis_demo.sql` kullanılabilir. Demo PostgreSQL 17’de doğrulandı. Her pilotta 120 atama, 96 varış, 12 iptal ve varış kaydı bulunmayan 12 görev vardır. Bu dosya varış raporunu bağımsız sınar.

**Bölge ve rol bütünlüğü.** Bağlanan çağrı ve olay ile atanan ambulans ve olay aynı pilot bölgeye ait olmalıdır. Rota adımlarında yalnızca atamanın bölgesindeki yol kesimleri kullanılabilir. Varış işlemini o görevin sorumlu ekip kullanıcısı, görev aktifken kaydeder.

## 8. Riskler ve kabul ölçütleri

| Risk | Önlem ve geçme koşulu |
| --- | --- |
| Onay kaybı ya da tekrar dokunma | Aynı gönderim kimliğiyle yeniden deneme sonrası yalnızca bir bildirim oluşmalı. Sunucu onayı yokken arayüz gönderimi doğrulanmış göstermemeli. |
| Bilgi girilmeden ekranın kapanması | İlk bildirim kuyrukta incelenebilmeli. Ek bilgi boşluğu kendiliğinden öncelik veya eşleşme kararı üretmemeli. |
| Ek bilgi geç geldi veya kaydetme onaylanmadı | Başarılı ek bilgi aynı kaydı güncellemeli. Başarısız güncelleme ilk kaydı etkilememeli. Konum gelirse adaylar yeniden sorgulanabilmeli; bağlantı ve görevlendirme operatör kararına bağlı kalmalı. |
| Başkasına ait ya da kapanmış kayda ek bilgi girilmesi | Güncelleme reddedilmeli ve çağrı kaydı değişmemeli. Vaka kartı doğrulaması ayrıca kontrol edilmeli. |
| Yanlış dokunma veya tekrarlanan iptal talebi | Bildirim sahibi aynı kayıt için bir bekleyen talep açabilir. Karara kadar bildirim açık kalır. Kapanmış ya da başkasının bildirimi değişmez. |
| Başka kullanıcıların bildirimleri veya aktif görevin etkilenmesi | İptal talebi yalnızca ilgili bildirimi işaretler. Bağlı diğer bildirimler ve aktif görevlendirme otomatik kapanmaz. |
| Belirsiz bildirimin kasıtlı sayılması | Sıklık, eksik konum, boş açıklama veya tek başına doğrulanamama sonuç üretmez. Operatör gerekçe yazar. Kasıt için senaryoda açık kanıt aranır ve yeni çağrılar bağımsız incelenir. |
| Yakın iki olayın karışması veya bir olayın kaçırılması | Eşleşme açıklanır ve operatör kararı gerekir. İki yakın ama ayrı olay testi farklı olay kayıtlarıyla tamamlanır. Eşik dışındaki benzer bildirim elle incelenebilir. |
| Yeni bildirimin kötüye kullanım sayılması | Bildirim sıklığına dayalı kota, kişi puanı ve otomatik engel uygulanmaz. Durum değişikliği bildirimi yeni çağrı kaydı olarak korunur ve açık olaya eklenebilir. |
| Hatalı, eksik veya teyitsiz konum | Konum kesinliği ve zaman görünür. Eksik konumda operatör incelemesi sürer, yanlış kesinlikte bir nokta gösterilmez. |
| Çakışan operatör işlemleri veya yanlış bağlantı | Kaydetme sırasında güncel durum yeniden kontrol edilir. Çift aktif atama engellenir. Düzeltme sonrası önceki karar geçmişte kalır. |
| Kapanma süresi, yol yönü veya rota bağlantısı hatası | Kapanma başlangıcı ve bitişi, tek yön ve bağlantısız rota ayrı ayrı sınanır. Kapalı veya yönü geçersiz aday uygun olarak görünmez. |
| Yol verisinin güncel olmaması veya tüm rotaların kapanması | Durumu bilinmeyen kesimler doğrulama gerektirir. Tüm adaylar elenirse gerekçe ve boş sonuç gösterilir. |
| Yanlış hastaya ait kart veya yetkisiz erişim | Eşleşme belirsizse kart açılmaz. Farklı ekibin erişimi reddedilir. Atama bittikten sonra erişim sonlanır. |
| Kamusal depoya özel veri ya da izinsiz katman eklenmesi | Yayımlanacak dosyalar ve Git geçmişi gözden geçirilir. Gerçek kişi verisi, hesap bilgisi ve lisansı belirsiz katman yayımlanmaz. |
| Simülasyonun gerçek sistem sanılması | Demo ekranı ve haritalar yapay örnek etiketi taşır. Yerel prototip dış sistemlere çağrı veya ekip emri göndermez. |
| Bölgeye veya kişiye karşı ayrımcılık ve kullanım güçlüğü | Aday eşleşme kişisel özelliklere ve geçmiş bildirimlere dayanmaz. Karar gerekçeleri görünür, simgeler metinle desteklenir. |

## 9. Hukuki ve etik değerlendirme

### Eğitim sürümü

Model, baştan yapay oluşturulan çağrı ve vaka bilgileriyle çalışır. Gerçek hasta isimleri, telefon numaraları, kimlik bilgileri, kişiyle ilişkili konumlar, sağlık kayıtları, ekran görüntüleri ve erişim anahtarları GitHub'a yüklenmez. Herkese açık haritalarda işaretlenen olaylar yapay olay olarak belirtilir. Harita ve veri katmanlarının atıf, lisans ve yeniden dağıtım koşulları veri envanterinde yer alır.

Serbest metin ve hassas konum, isim yazılmasa bile bir kişiyi dolaylı tanımlayabilir. Demo verisi, haritalar ve maketler yapay örneklerle hazırlanır. Git geçmişine gerçek metin, özel konum veya hasta bilgisi eklenmez. Kart erişim kaydı olay açıklamasını veya sağlık içeriğini kopyalamaz. Operatör, kullanıcı beyanını doğrulanmış bilgi ve ekiple paylaşılan görev özetinden ayrı görür. Formu atlamak bildirim gönderimini, erişilebilirliği veya incelemeyi engellemez. İptal talebi kullanıcı beyanı olarak, kasıt kararı ise gerekçeli operatör sonucu olarak tutulur. Talep tek başına kötüye kullanım işareti oluşturmaz. İnceleme sonuçları kişi profiline dönüştürülmez.

### Gerçek sistem düşünülürse

Sağlık verileri 6698 sayılı Kanun'un 6. maddesi kapsamında özel nitelikli kişisel veridir. Gerçek bir uygulamada kurumun işleme şartını, işlemenin amacını, kapsamını ve yetki sınırlarını belirlemesi gerekir. 4. maddedeki amaçla bağlantılı, sınırlı ve ölçülü işleme ile amaç için gerekli süre kadar saklama ilkeleri veri tasarımına yön verir. Sağlık verisine erişim ayrıca hizmetin bağlamı ve Kişisel Sağlık Verileri Hakkında Yönetmelik açısından değerlendirilir. İsteğe bağlı formu doldurmak veya “Başka biri için” seçmek, üçüncü kişinin gerçek sağlık verisini işleme yetkisi oluşturmaz. Gerçek bir uygulamada kurum, erişim kapsamını olay ve görevle sınırlayan koşulları ayrıca belirler.

Gerçek uygulamaya geçiş için yetkili kurum değerlendirmesi, rol bazlı ve olayla sınırlı erişim, erişim kayıtlarının denetimi, güncel bilgi doğrulaması, saklama ve silme planı, güvenlik önlemleri, olay müdahale süreci ve üçüncü taraf veya yurt dışı aktarımı varsa bunun ayrıca hukuki değerlendirmesi gerekir. Eğitim tasarımı bu konuları gereksinim olarak belgeler. Gerçek kurum entegrasyonu ve mevzuata uygunluk onayı ayrı çalışmalardır.

- [KVKK – Özel Nitelikli Kişisel Verilerin İşlenmesine İlişkin Rehber](https://www.kvkk.gov.tr/Icerik/8184/Ozel-Nitelikli-Kisisel-Verilerin-Islenmesine-Iliskin-Rehber)
- [KVKK – Kişisel verilerin işlenmesindeki genel ilkeler](https://www.kvkk.gov.tr/SharedFolderServer/CMSFiles/d077b665-66b6-4615-975a-249f93e084ba.pdf#page=13)
- [Resmî Gazete – Kişisel Sağlık Verileri Hakkında Yönetmelik](https://resmigazete.gov.tr/eskiler/2019/06/20190621-3.htm)

## 10. Çalıştırma ve teslim dosyaları

- [Pilot yol katmanları](Veri/) QGIS’te doğrudan açılabilir. [QGIS projesi](Acil_Cagri_Simulasyonu.qgz) Ankara ambulans dağılımı düzenini içerir. Veritabanı katmanları için yerel PostGIS bağlantısı gerekir.
- PostgreSQL 17, PostGIS ve pgRouting kullanıldı. [SQL dosyaları](sql/) mevcut şemaya dayanır ve 06 ile başlar. Yerel veritabanı yedeği depoya dahil değildir. Boş veritabanını yalnızca bu dosyalardan kurmak mümkün değildir.
- [Bağımsız varış demosu](sql/varis_demo.sql) için PostgreSQL bağlantısı hazırken proje kökünde `psql -f sql/varis_demo.sql` çalıştırılabilir. Demo geçici tablolar kullanır.

[Dosya rehberi](DOSYA_REHBERI.md) · [Rapor](Rapor/GMT352_Final_Report.pdf) · [Üç haritanın PDF ve PNG dosyaları](Haritalar/)

### Demo senaryosu

Demo üç çağrıyla başlar. İkinci bildirimin sahibi ilk kayıt onayından sonra örnek açıklama ekler. Operatör mevcut satırın güncellendiğini görür. İlk iki bildirim spor salonundaki aynı olaya aittir. Üçüncü çağrı yakın konumdaki farklı bir olayı bildirir. Operatör kararları sistemde görünür. Yol kapanması ilk rotayı eler ve açık alternatif haritada gösterilir. Atanan ekip kısa, yapay vaka kartını açabilir. Ayrı testlerde bütün rotalar kapatılır, yanlış dokunma için iptal talebi açılır ve kasıtlı olduğu simülasyonda açıkça belirtilen bildirim gerekçesiyle incelenir. Gerçek bir durumun kötüleşmesi nedeniyle yapılan tekrar bildirim de ayrı örnek olarak sınanır.

<details>
<summary>Ders takvimi ve ayrıntılı kabul ölçütleri</summary>

| Tarih | Teslim ve kontrol |
| --- | --- |
| 8 Aralık | GitHub deposu erişilebilir. Problem, BM amacı, çalışma alanı, paydaşlar, etik-hukuki değerlendirme ve gereksinimler README'de yer alır. |
| 15 Aralık | ER diyagramı ve üç ek diyagram tamamlanır. Ek diyagramlar kullanım senaryosu, sıralama ve durum makinesidir. |
| 22 Aralık | GeoPackage–Shapefile karşılaştırması, PostGIS aktarımı, tablo başına en az 200 satır hedefi ve en az beş sorgunun örnek sonuçları hazır olur. |
| 27 Aralık 23.59 | En fazla 10 sayfalık rapor, proje bağlantısıyla birlikte Hadi'ye yüklenir. |

### 15 Aralık teslimi · Gereksinimler II ve diyagramlar

| Gereksinim | Kabul ölçütü |
| --- | --- |
| G2-01 · Tek tuşla dijital bildirim | Sunucu kaydı onayladığında alındı mesajı görünür. Aynı gönderim kimliğiyle yeniden deneme ikinci kayıt oluşturmaz. |
| G2-06 · Gönderim sonrası ek bilgi | Form atlanabilir. Onaylanan bildirime eklenen açıklama veya konum aynı kimlikle operatöre ulaşır. Kayıt sayısı artmaz. |
| G2-02 · Operatör değerlendirmesi | Konum eksik olsa bile bildirim kuyruğa düşer. Aday eşleşme tavsiye olarak gösterilir ve kullanıcı bilgisi üzerinden ret uygulanmaz. |
| G2-03 · Olay ve karar geçmişi | Operatör mevcut olaya bağlayabilir, yeni olay açabilir veya bağı ayırabilir. Karar geçmişi ve çağrı kaydı korunur. |
| G2-04 · Görevlendirme ve rota | Aktif görev çakışması engellenir. Rotaya ilişkin sorgular atama bağlamında çalışır. Açık rota kalmadığında sonuç açıkça gösterilir. |
| G2-07 · İptal talebi | Bildiren kendi açık kaydı için onaylı bir talep gönderebilir. Operatör gerekçeli karar verir. Diğer bildirimler ve ekip ataması otomatik değişmez. |
| G2-08 · Şüpheli bildirim incelemesi | Operatör şüpheyi ve sonucunu ayrı kaydeder. Açık kanıt yokken kasıt kararı yazılmaz. Yeni bildirimler normal kuyruğa düşer. |
| G2-05 · Ekip erişimi | Görev ayrıntılarına aktif ataması olan ekip erişebilir. İsteğe bağlı yapay vaka kartı, eşleşme doğrulandığında açılır. |

</details>

### Literatür ve veri kaynakları

*Generating a spatial coverage plan for the emergency medical service on a regional scale* çalışması, ambulans hareketlerinden elde edilen GPS verisini yol ağı nitelikleriyle birleştirerek seyahat süresini modelledi. Buradan aldığımız tasarım kararı, kuş uçuşu yakınlığı yalnızca ambulans adaylarını sıralamak için kullanmak ve rota karşılaştırmasını yol kesimleri, kapanmalar ve ayrı senaryo süreleriyle yapmak. Çalışmanın tahmin yöntemi öğrenci prototipinde uygulanmadı. [Makale](https://www.sciencedirect.com/science/article/pii/S0966692320309662)

Yol verileri © [OpenStreetMap katkıda bulunanlar](https://www.openstreetmap.org/copyright), ODbL 1.0. Geofabrik indirmeleri [Türkiye](https://download.geofabrik.de/europe/turkey.html) ve [Washington](https://download.geofabrik.de/north-america/us/washington.html).

[İlk tasarım planı ve değerlendirme notları](TASARIM_PLANI.md)
