# Acil Çağrı Eşleştirme ve Ambulans Rota Simülasyonu

**[Güncel dosya rehberi, sorgular ve sonuçlar](DOSYA_REHBERI.md)** · Aşağıdaki plan projenin tasarım aşamasını belgeler.

GMT 352 Coğrafi Bilgi Sistemleri final projesi · Tasarım ve uygulama planı

> Eğitim simülasyonu. Çağrılar, ambulanslar, süreler ve vaka bilgileri yapaydır. Proje yalnızca uygulama içi, yapay olay bildirimleri alır. Tasarım kararları ve kabul ölçütleri aşağıda tanımlanmıştır. Uygulama ve sorgu sonuçları geliştirildikçe ayrıca raporlanacaktır.

[Üç ekran maketi ve tasarım gerekçeleri](TASARIM_TASLAGI.md) · [Dört diyagramın görsel rehberi](DIYAGRAMLAR.md)

## 1. Problem, amaç ve başarı tanımı

Kullanıcı uygulamadaki **Acil Bildirim Gönder** düğmesine bir kez dokunarak operatör paneline dijital bildirim iletir. Buradaki çağrı, uygulama üzerinden oluşturulan bildirim kaydıdır. Aynı olayı birden fazla kişi bildirebilir. Birbirine yakın iki bildirim aynı olaya ait olabileceği gibi farklı acil durumları da anlatabilir. Ayrıca bir yol kapanması, ekibin kullanabileceği güzergâhları değiştirebilir.

Bu proje iki soruyu inceler:

1. Bir operatör, yeni bildirim için konum ve zaman bakımından yakın açık olayları nasıl bulabilir ve yanlış eşleştirmeyi nasıl düzeltebilir?
2. Bir olay için hazırlanan aday güzergâhların hangileri belirli bir saatte kullanılabilir ve bunların tahmini süreleri nasıl karşılaştırılır?

Başarı, yapay test durumlarında çağrı kayıtlarının korunması, operatör kararlarının izlenebilmesi ve kapalı kesim kullanan rotaların uygun seçenekler arasına girmemesiyle ölçülür. Sonuçlar test verisi üzerindeki davranışı gösterir. Gerçek müdahale sürelerine ilişkin sonuç çıkarmak için ayrı bir saha değerlendirmesi gerekir.

Proje **BM Amaç 3 – Sağlık ve Kaliteli Yaşam** ile ilişkilidir. **3.8.1 Temel sağlık hizmetlerinin kapsanması**, birden fazla hizmet göstergesinden oluşan resmî bir ölçüttür. Bu proje, bir pilot alanda belirli örnek rota süresi içinde erişilebilen yapay olayların oranı ve kapalı yol nedeniyle erişilemeyen örneklerin sayısı gibi yerel erişim ölçüleri üretmeyi planlar. Bunlar planlamaya katkı sağlayabilecek proje ölçüleridir. Resmî göstergeyi veya gerçek sağlık hizmeti kapsamını hesaplamak için gerekli nüfus ve hizmet verileri bu tasarımın kapsamında yer almaz. [BM 3.8.1 gösterge tanımı](https://unstats.un.org/sdgs/metadata/files/Metadata-03-08-01.pdf)

## 2. Çalışma alanı ve proje sınırları

- **Çalışma alanı:** Tasarım farklı ülkelerdeki çalışma bölgelerini destekler. İlk uygulama Ankara (Türkiye) ve Seattle (ABD) içinde seçilecek iki küçük pilotla sınanacak. Pilot sınırları ve kullanılacak yol kesimleri veri hazırlığında kesinleştirilecek.
- **Temel teslim:** GeoPackage katmanları, QGIS DB Manager ile PostGIS aktarımı, ilişkisel model, diyagramlar, tablo başına en az 200 satır hedefi, en az beş sorgu ve örnek sonuç haritaları. Ekran taslağı akışı anlatır.
- **Rota modeli:** Küçük bir ağda hazırlanmış bağlantılı aday güzergâhlar karşılaştırılır. Süreler senaryo girdisidir. Tüm ağ için en hızlı rotayı bulma iddiası kapsam dışıdır.
- **Vaka kartı:** Özgün ekip hazırlığı fikrini göstermek için kısa, isteğe bağlı bir ekran. Kartta yapay bir vaka kodu, operatörün örnek notu, kayıt zamanı ve ekipçe onaylanabilir genel hazırlık listesi bulunabilir.
- **Uygulama sınırı:** 112 ve e-Nabız bağlantısı, gerçek konum takibi, telefon görüşmesi ve ses kaydı, tam sağlık geçmişi, tahlil sonuçları, canlı trafik, çağrı sahibinin puanlanması, otomatik ekip atama, teşhis ve tedavi önerileri kapsam dışıdır.

## 3. Paydaşlar, yetkiler ve ekranlar

| Paydaş | Erişim ve karar |
| --- | --- |
| Bildirim gönderen kullanıcı | Uygulama üzerinden tek tuşla bildirim gönderir. Gönderim durumunu görür ve kayıt onayından sonra isteğe bağlı olarak açıklama veya olay konumu ekler. |
| Çağrı operatörü | Bildirimi ve haritadaki aday olayları görür. Olayla ilişkilendirir, ayrı olay açar, düzeltir veya ek bilgiyi kaydeder. Ekip görevlendirme kararı operatöre aittir. |
| Görevlendirilen ekip | Kendi aktif atamasının olay konumunu, konumun kesinliğini, rota durumunu ve varsa yapay vaka kartını görür. |
| Eğitmen veya demo izleyicisi | Yalnızca örnek haritaları, yapay verileri ve proje belgelerini inceler. |
| Veri hazırlayan proje ekibi | Yapay kayıt üretir, veri kaynaklarını ve izinleri belgelendirir, testleri çalıştırır. |

Kullanıcı ekranında simülasyon etiketi, **Acil Bildirim Gönder** düğmesi ve gönderim durumu bulunur. İlk onaydan sonra kullanıcı açıklama ve konum ekleyebilir veya formu geçebilir. Operatör ekranında çağrı listesi, harita ve eşleşme paneli bulunur. Olası eşleşme, mesafe ve zaman farkıyla açıklanır. Ekip ekranında olay noktası, rota seçenekleri, yaklaşım yönü ve varsa vaka kartı bulunur. Belirsizlikler metinle de gösterilir. Renk tek başına anlam taşımaz. Ekran maketinde gösterilen rol ayrımı, çalışan bir uygulamaya dönüşürse veri erişimi katmanında da uygulanır.

## 4. İş akışı ve karar kuralları

1. **Uygulamadan tek tuşla bildir.** Düğmeye dokunulduğunda uygulama bir gönderim kimliği üretir. Sistem kayıt zamanını ekler ve bildirimi operatörün kuyruğuna alır. Demo önceden hazırlanmış konumları kullanır. Bildirenin cihaz konumu olay konumundan farklı olabilir. Olay konumu bilinmiyorsa bildirim yine kaydedilir ve konum eksik olarak işaretlenir. Uygulama sunucu onayından sonra “Bildirim alındı” gösterir. Bağlantı kesilirse gönderimin doğrulanamadığını belirtir ve aynı kimlikle yeniden denemeye izin verir.
   - **İsteğe bağlı ek bilgi.** Sunucu onayından sonra “Kimin için?” (Kendim için / Başka biri için / Belirtemiyorum) ve “Ne oldu?” alanları açılır. Kullanıcı kısa bir açıklama veya olay konumu ekleyebilir ya da ekranı geçebilir. İlk bildirim ve operatör incelemesi bu alanları beklemez. Yalnızca bildirimin sahibi olan oturum, açık durumdaki kendi bildirimini güncelleyebilir. Ek bilgi kaydı ayrı onaylanır, aynı bildirimde zaman ve kullanıcı beyanı etiketiyle operatöre görünür. Onay alınamazsa ilk kayıt korunur. Olay kapandığında ek bilgi düzenlemesi kapanır. Demoda gerçek hasta kimliği veya sağlık geçmişi girilmez. “Bildirim alındı” ilk kaydın onayıdır. Ekip durumunu ayrıca operatör belirler.
2. **Aday olayları bul.** Örnek başlangıç parametreleri 100 metre ve 5 dakikadır. Eşikler senaryo testine aittir ve sonuçlarla birlikte kaydedilir. Yalnızca açık olaylar adaydır. Zaman karşılaştırması olayın son bildiriminin kayıt zamanına göre yapılır. Olay türü ve konum kesinliği operatöre bağlam sağlar. Eksik konumda çağrı kaydı korunur ve operatör incelemesi devam eder. Sonradan konum eklenirse operatör aday aramasını yenileyebilir. Kullanıcının bildirdiği konum, doğrulanmış olay konumunu, mevcut bağlantıyı veya atamayı otomatik değiştirmez.
3. **Kararı operatöre bırak.** Operatör çağrıyı açık olaya bağlayabilir, yeni olay açabilir veya incelemede tutabilir. Aynı kişi tekrar bildirim yaparsa yeni bilgi eklenebilir. Sonradan yanlış bağlantı saptanırsa ilişki düzeltilir, önceki karar ve gerekçe geçmişte tutulur. Yakınlık tek başına asılsız ihbar, düşük öncelik veya çağrı reddi gerekçesi olamaz.
   - **Yanlışlıkla gönderim.** Kullanıcı, onaylanmış ve açık olan kendi bildirimi için **Yanlışlıkla gönderdim** seçeneğini onaylayabilir. Talep aynı bildirime eklenir ve operatör kuyruğunda işaretlenir. **İptal talebi iletildi** mesajı, talebin kayda alındığını bildirir. Operatör, bildirimi açık tutabilir veya gerekçesiyle kapatabilir. Aktif görevlendirme ve aynı olaya ait diğer bildirimler ayrı değerlendirilir.
   - **Şüpheli bildirim incelemesi.** Operatör elindeki somut tutarsızlığı gerekçesiyle kayda alır. İnceleme sonucu **doğrulanamadı**, **yanlışlıkla gönderildi** veya yapay senaryoda açık kanıt varsa **kasıtlı asılsız olduğu belirlendi** olabilir. İnceleme kaydı çağrıyı kapatmaz, önceliğini düşürmez veya sonraki bildirimleri engellemez.
4. **Atamayı ve rotayı değerlendir.** Sorgu müsait ambulans adaylarını listeler. Kuş uçuşu yakınlığı bir ön eleme ölçütüdür. Operatör seçimi sonrası yalnızca seçilen ambulans ve olaya ait, doğru yönde bağlanan aday rotalar karşılaştırılır. Senaryo anındaki kapanmalar uygulanır. Kapanma durumu bilinmeyen rota doğrulama gerektirir. Açık aday yoksa bu sonuç açıkça gösterilir.
5. **Ekip bilgilerini göster.** Ekip, operatörün görev için paylaştığı kısa olay özetini görür. Vaka kartı yalnızca aktif atamaya bağlı ve örnek hasta eşleşmesi doğrulanmışsa açılır. Bildiren kişi hasta olarak varsayılmaz. Kartın bulunmaması çağrı ve rota akışını durdurmaz. Kart görüntüleme ve atama değişiklikleri kayda alınır.

## 5. Veri modeli ve bütünlük

| Varlık | İşlev ve ilişki |
| --- | --- |
| Çalışma Bölgesi | Ülke, şehir, IANA saat dilimi ve pilot sınırı. Bildirim, olay, ambulans ve yol kesimi bir bölgeye bağlıdır. |
| Kullanıcı | Yapay kullanıcı kodu ve rol. Bildirim sahibi, karar sahibi ve vaka kartı erişim kaydı bu varlığa bağlanır. |
| Çağrı | Benzersiz gönderim kimliği, yapay bildiren kullanıcı bağlantısı, bildirim zamanı, bildirilen olay noktası, konum kesinliği, isteğe bağlı kişi seçeneği, açıklama ve ek bilgi zamanı. Değerlendirme öncesinde olay bağlantısı boş olabilir. |
| Olay | Operatörce doğrulanan olay noktası, türü, açılış zamanı, durumu ve ekiple paylaşılabilecek kısa olay özeti. Bir olaya birden fazla çağrı bağlanabilir. |
| Çağrı Kararı | Bağlama, ayırma, iptal talebi, operatörün iptal kararı ve asılsız bildirim incelemesi aynı çağrının geçmişinde tutulur. Kayıt türü, işlem rolü ve örnek kimliği, zaman, gerekçe ve varsa sonuç ayrı alanlardır. Olay bağlantısı değişmediyse önceki ve yeni olay alanları boş kalabilir. |
| Ambulans | Senaryodaki konum, konum zamanı ve müsaitlik durumu. |
| Görevlendirme | Olay, ambulans, sorumlu ekip kullanıcısı, atama zamanı, varsa varış zamanı ve görev durumu. Bir ambulansın aynı anda birden fazla aktif ataması oluşması engellenir. |
| Yol Kesimi | Çizgi geometrisi, bağlantı uçları, geçiş yönü ve örnek süre. |
| Yol Kapanması | Yol kesimi ve başlangıç/bitiş zamanı. Kapanmalar başlangıç dâhil, bitiş hariç olarak sorgulanır. |
| Aday Rota | Belirli bir görevlendirmeye ait başlangıçtan olay yerine uzanan örnek güzergâh. Bir atamanın birden fazla adayı olabilir. |
| Rota Kesimi | Rotanın yol kesimlerini geçiş sırasıyla ve yönüyle bağlar. |
| Vaka Özeti | Olaya bağlı isteğe bağlı yapay vaka kartı. |
| Erişim Kaydı | Vaka kartı görüntüleme girişiminin rolü, zamanı ve sonucu. Sağlık içeriği burada tekrarlanmaz. |

Yabancı anahtarlar, zorunlu alanlar ve durum kısıtları şemada tanımlanır. Bir çağrının en fazla bir güncel olay bağlantısı olur ve gönderim kimliği benzersizdir. Bağlantı değişikliği ile karar kaydı tek işlemde yazılır. Aynı oturumdan aynı gönderim kimliğiyle yapılan ilk gönderim tekrarı mevcut kaydı döndürür. Gönderim kimliği tek başına düzenleme yetkisi sağlamaz. Ek bilgi güncellemesi sahiplik ve açık durum kontrollerinden sonra mevcut kayda yazılır. Alan boşluğu ile açıkça “Belirtemiyorum” seçilmesi ayrı saklanır. Kullanıcının bilinçli olarak başlattığı yeni bildirim yeni bir kimlik alır. Ayrı kişilerce yapılan farklı bildirimlerin her biri korunur. İptal talebi sadece sahiplik ve açık durum denetiminden sonra yazılır. Yinelenen talep aynı bekleyen kayda karşılık gelir. Operatör kararı ile bildirim durumunun değişmesi gerekiyorsa birlikte kaydedilir. Açık, bağlı ve kapalı yaşam döngüsü durumları inceleme sonucundan bağımsızdır. Yol kesimi süreleri pozitif olmalı ve rota kesimleri birbirine bağlanmalıdır. Eksik veya eski konum, kapanma ve müsaitlik bilgisinin etkisi örneklerde ayrıca gösterilir.

## 6. Veri hazırlama ve CBS yöntemi

1. **Veri envanteri oluştur.** Her katman için kaynak, tarih, koordinat sistemi, geometri türü, yapay olup olmadığı ve yeniden paylaşım koşulunu kaydet. Ankara ve Seattle için pilot sınırı katmanları oluştur. Açık yol katmanlarını [Türkiye](https://download.geofabrik.de/europe/turkey.html) ve [Washington](https://download.geofabrik.de/north-america/us/washington.html) GeoPackage arşivlerinden kes. [OpenStreetMap atfını ve lisansını](https://www.openstreetmap.org/copyright) kaydet. Koşullar doğrulanamazsa demo maketindeki şematik sınır kullanılabilir. Gerçek veri şartı için kaynağı ve kullanım koşulları doğrulanmış bir yol katmanı rota analizine dahil edilir. Ders için belirli katmanların zorunlu olup olmadığı gerektiğinde öğretim elemanıyla netleştirilir.
2. **GeoPackage hazırla.** Nokta, çizgi ve alan katmanlarını tek dosyada tut. Shapefile ile karşılaştırmada çoklu katman depolamayı, alan adı ve türlerindeki esnekliği, dosya bütünlüğünü ve birlikte çalışabilirliği ele al. Katmanları QGIS DB Manager üzerinden PostGIS'e aktar.
3. **Geometriyi doğrula.** Verinin kaynak koordinat sistemini kontrol et. Her sorguyu çalışma bölgesine göre sınırla. Kuş uçuşu yakınlığı metreyle ölç. QGIS’te mesafe ve yol ağı işlemlerinde her pilot için uygun projeksiyonu seç. Farklı bölgeler arasında bildirim eşleştirme ve rota atamasına izin verme. Dönüşüm ve birim kontrolünü bilinen örnek noktalarla doğrula. Ölçülen yakınlığı haritada kuş uçuşu mesafe olarak etiketle.
4. **Yapay kayıtları üret.** Sabit tohumla yeniden üretilebilen örnekler ve elle hazırlanan sınır durumları kullan. PDF puanlama tablosuna göre hedef tablo başına en az 200 satırdır. Yapay senaryolar ilişkileri ve bütünlük kurallarını koruyacak şekilde üretilecektir. Gerçek yol ağına ilişkin kaynak ve örnek senaryo kayıtları belgelenir. Senaryo testleri için bazı çağrılar bir olaya bağlı, bazıları incelemede ve bazıları yaklaşık konumlu olur. Veriler gerçek kişilerden veya gerçek çağrı geçmişinden türetilmez.
5. **İncelemeyi yeniden çalıştırılabilir tut.** Şema, veri üretimi, mekânsal sorgular ve özet sonuçlar sürümlenir. Veri kaynağı, eşikler, senaryo zamanı ve beklenen sonuç raporda kayıt altına alınır. Kamuya açık repo için yalnızca paylaşılabilir örnek verileri ve proje belgelerini kullan.

## 7. PostGIS sorguları ve değerlendirme

| Sorgu | Çıktı ve değerlendirme |
| --- | --- |
| S1 · Aday olaylar | Bildirilen konumu olan çağrıya yakın açık olaylar. Uzaklık, zaman farkı ve konum kesinliği birlikte gösterilir. Konum sonradan gelirse sorgu yeniden çalıştırılabilir. |
| S2 · Olayın bildirimleri | Olayla ilişkili çağrılar, son karar, varsa iptal talebi veya inceleme sonucu, güncel ek bilgi ve güncellenme zamanı. Özet, görevle ilgili minimum alanlarla sınırlıdır. |
| S3 · Ambulans adayları | Müsait örnek ambulansların olay noktasına mesafe sırası ve konum verisinin zamanı. |
| S4 · Kapanmadan etkilenen rotalar | Senaryo anında kapalı olan veya durumu belirsiz kesimleri kullanan adaylar ve nedenleri. |
| S5 · Kullanılabilir rotalar | Geçerli ve açık adayların tahmini süre sırası; hiçbir açık aday yoksa açıklamalı sonuç. |
| S6 · Varış süresi raporu | Pilot bölgenin yerel saatine göre günlük, haftalık ve aylık atama, varış, iptal ve varış kaydı bulunmayan görev sayıları. Geçerli varışlar için ortalama ve medyan süre. [SQL](sql/varis_ozeti.sql) |

Sonuçlar için beklenen/elde edilen karşılaştırması hazırlanır. Bilinen aynı olay ve ayrı olay çiftlerinde doğru aday, fazladan aday ve kaçırılan aday sayıları raporlanır. Eşik değerleri sınır örnekleriyle karşılaştırılır. Rota değerlendirmesinde açık/kapalı sınıflandırması ve süre sırası test edilir. Eşit sürelerde rota kimliğiyle tutarlı sıralama kullanılır. Bu değerlendirme yapay senaryoya özgüdür.

**Varış verisi.** Bir Görevlendirme satırı bir ambulans atamasını temsil eder. Sistem atama anını kaydeder. Görevli ekip, senaryoda olay yerine geldiğinde varış zamanını kaydeder. İki zaman `timestamptz` olarak tutulur. Varış zamanı ilk başarılı kayıtla sabitlenir ve atama zamanından önce olamaz. Süre, **varış zamanı − atama zamanı** farkından dakika olarak hesaplanır. Aday rotanın tahmini süresi ayrı bir ölçüdür.

Rapor günü, haftası ve ayı atamanın pilot bölgedeki yerel saatine göre belirlenir. Ankara için `Europe/Istanbul`, Seattle için `America/Los_Angeles` kullanılır. Hafta pazartesi başlar. İptal edilen ve geçerli varış kaydı bulunmayan görevler ayrı sayılır, süre ortalamasına ve medyana girmez. Bir olaya iki ambulans atanırsa raporda iki atama sayılır. İlk bildirimden ilk varışa kadar geçen süre farklı bir olay ölçüsüdür ve bu rapora karıştırılmaz. [PostgreSQL zaman işlevleri](https://www.postgresql.org/docs/current/functions-datetime.html)


**Çalıştırılabilir deneme.** [Yapay varış veri seti](sql/varis_demo.sql) geçici tablolarda 240 atama üretir ve raporu çalıştırır. PostgreSQL bağlantısı hazırken proje kökünde `psql -f sql/varis_demo.sql` kullanılabilir. Demo PostgreSQL 17’de doğrulandı. Her pilotta 120 atama, 96 varış, 12 iptal ve varış kaydı bulunmayan 12 görev vardır. Bu dosya varış raporunu bağımsız sınar. Ödevin bütün tabloları için veri üretimi ve gerçek yol içe aktarımı ayrı uygulanacaktır.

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

## 10. Demo ve teslim planı

Demo üç çağrıyla başlar. İkinci bildirimin sahibi ilk kayıt onayından sonra örnek açıklama ekler. Operatör mevcut satırın güncellendiğini görür. İlk iki bildirim spor salonundaki aynı olaya aittir. Üçüncü çağrı yakın konumdaki farklı bir olayı bildirir. Operatör kararları sistemde görünür. Yol kapanması ilk rotayı eler ve açık alternatif haritada gösterilir. Atanan ekip kısa, yapay vaka kartını açabilir. Ayrı testlerde bütün rotalar kapatılır, yanlış dokunma için iptal talebi açılır ve kasıtlı olduğu simülasyonda açıkça belirtilen bildirim gerekçesiyle incelenir. Gerçek bir durumun kötüleşmesi nedeniyle yapılan tekrar bildirim de ayrı örnek olarak sınanır.

| Tarih | Teslim ve kontrol |
| --- | --- |
| 8 Aralık | GitHub deposu erişilebilir. Problem, BM amacı, çalışma alanı, paydaşlar, etik-hukuki değerlendirme ve gereksinimler README'de yer alır. |
| 15 Aralık | ER diyagramı ve üç ek diyagram tamamlanır. Ek diyagramlar kullanım senaryosu, sıralama ve durum makinesidir. |
| 22 Aralık | GeoPackage–Shapefile karşılaştırması, PostGIS aktarımı, tablo başına en az 200 satır hedefi ve en az beş sorgunun örnek sonuçları hazır olur. |
| 27 Aralık 23.59 | En fazla 10 sayfalık rapor, proje bağlantısıyla birlikte Hadi'ye yüklenir. |

[Ekran taslağı ve üç maket](TASARIM_TASLAGI.md) · [Dört diyagram](DIYAGRAMLAR.md)

## 15 Aralık teslimi · Gereksinimler II ve diyagramlar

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

## PDF değerlendirmesi ve kalan işler

| PDF ölçütü | Tasarımda karşılığı ve uygulama kanıtı |
| --- | --- |
| Problem, Amaç 3 ve göstergeye katkı | Bölüm 1’de kapsam ve yerel erişim ölçüleri tanımlandı. Pilot veriyle elde edilen değerler sonuç raporuna eklenecek. |
| İlgili Scopus makalesi ve tasarıma etkisi | Aşağıdaki aday makale ve tasarım bağlantısı belgelendi. Makale kaydı Scopus üzerinden ayrıca doğrulanacak. |
| Mini-dünya, aktörler ve kullanım | Ankara ve Seattle pilotları belirlendi. Kesin pilot sınırları henüz seçilmedi. Roller, kararlar ve yetki sınırları README ile ekran taslağında tanımlandı. |
| ER ve üç ek tasarım diyagramı | ER’de 13 varlık var. Kullanım senaryosu, sıralama ve durum makinesi [diyagram rehberinde](DIYAGRAMLAR.md). |
| Gerçek veri entegrasyonu | Paylaşım koşulları doğrulanmış bir pilot yol katmanı seçilecek ve aday rota sorgularında kullanılacak. Bildirimler, konum senaryoları ve vaka kartları yapay kalacak. |
| Veri miktarı | PDF görev açıklamasında en az 200 yapay kayıt, puanlama tablosunda tablo başına en az 200 satır yer alıyor. Üretim planı iki ölçütü de izler. Uygulamada tablo bazlı sayımlar ve yabancı anahtar kontrolleri raporlanacak. |
| Beş sorgu ve ilk bulgular | S1–S5 ve beklenen davranışlar tanımlandı. PostGIS çıktıları ve örnek haritalar uygulama aşamasında eklenecek. |
| Final raporu | En fazla 10 sayfa; veri kaynağı, tasarım, test sonuçları, sınırlamalar ve repo bağlantısı raporda yer alacak. |

**Literatür adayı.** *Generating a spatial coverage plan for the emergency medical service on a regional scale* çalışması, ambulans hareketlerinden elde edilen GPS verisini yol ağı nitelikleriyle birleştirerek seyahat süresini modelledi. Buradan aldığımız tasarım kararı, kuş uçuşu yakınlığı yalnızca ambulans adaylarını sıralamak için kullanmak ve rota karşılaştırmasını yol kesimleri, kapanmalar ve ayrı senaryo süreleriyle yapmak. Çalışmanın tahmin yöntemi öğrenci prototipinde uygulanmayacak. [Makale](https://www.sciencedirect.com/science/article/pii/S0966692320309662)
