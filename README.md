# Acil Çağrı Eşleştirme ve Ambulans Rota Simülasyonu

GMT 352 Coğrafi Bilgi Sistemleri final projesi · Tasarım ve uygulama planı

> Eğitim simülasyonu. Çağrılar, ambulanslar, süreler ve vaka bilgileri yapaydır. Proje yalnızca uygulama içi, yapay olay bildirimleri alır. Tasarım kararları ve kabul ölçütleri aşağıda tanımlanmıştır. Uygulama ve sorgu sonuçları geliştirildikçe ayrıca raporlanacaktır.

## 1. Problem, amaç ve başarı tanımı

Kullanıcı uygulamadaki **Acil Bildirim Gönder** düğmesine bir kez dokunarak operatör paneline dijital bildirim iletir. Buradaki çağrı, uygulama üzerinden oluşturulan bildirim kaydıdır. Aynı olayı birden fazla kişi bildirebilir. Birbirine yakın iki bildirim aynı olaya ait olabileceği gibi farklı acil durumları da anlatabilir. Ayrıca bir yol kapanması, ekibin kullanabileceği güzergâhları değiştirebilir.

Bu proje iki soruyu inceler:

1. Bir operatör, yeni bildirim için konum ve zaman bakımından yakın açık olayları nasıl bulabilir ve yanlış eşleştirmeyi nasıl düzeltebilir?
2. Bir olay için hazırlanan aday güzergâhların hangileri belirli bir saatte kullanılabilir ve bunların tahmini süreleri nasıl karşılaştırılır?

Başarı, yapay test durumlarında çağrı kayıtlarının korunması, operatör kararlarının izlenebilmesi ve kapalı kesim kullanan rotaların uygun seçenekler arasına girmemesiyle ölçülür. Sonuçlar test verisi üzerindeki davranışı gösterir. Gerçek müdahale sürelerine ilişkin sonuç çıkarmak için ayrı bir saha değerlendirmesi gerekir.

Proje, acil sağlık hizmetine erişimi destekleyen bir iş akışını incelemesi bakımından **BM Sürdürülebilir Kalkınma Amacı 3 – Sağlık ve Kaliteli Yaşam** ile ilişkilidir.

## 2. Çalışma alanı ve proje sınırları

- **Çalışma alanı:** Pilot çalışma alanı daha sonra belirlenecek. Seçilen alanda çalışma sınırı, yol kesimleri, aday rotalar ve yapay olay noktaları modellenir.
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

Kullanıcı ekranında simülasyon etiketi, **Acil Bildirim Gönder** düğmesi ve gönderim durumu bulunur. Operatör ekranında çağrı listesi, harita ve eşleşme paneli bulunur. Olası eşleşme, mesafe ve zaman farkıyla açıklanır. Ekip ekranında olay noktası, rota seçenekleri, yaklaşım yönü ve varsa vaka kartı bulunur. Belirsizlikler metinle de gösterilir. Renk tek başına anlam taşımaz. Ekran maketinde gösterilen rol ayrımı, çalışan bir uygulamaya dönüşürse veri erişimi katmanında da uygulanır.

## 4. İş akışı ve karar kuralları

1. **Uygulamadan tek tuşla bildir.** Düğmeye dokunulduğunda uygulama bir gönderim kimliği üretir. Sistem kayıt zamanını ekler ve bildirimi operatörün kuyruğuna alır. Demo önceden hazırlanmış konumları kullanır. Bildirenin cihaz konumu olay konumundan farklı olabilir. Olay konumu bilinmiyorsa bildirim yine kaydedilir ve konum eksik olarak işaretlenir. Uygulama sunucu onayından sonra “Bildirim alındı” gösterir. Bağlantı kesilirse gönderimin doğrulanamadığını belirtir ve aynı kimlikle yeniden denemeye izin verir.
   - **İsteğe bağlı ek bilgi.** Sunucu onayından sonra “Kimin için?” (Kendim için / Başka biri için / Belirtemiyorum) ve “Ne oldu?” alanları açılır. Kullanıcı kısa bir açıklama veya olay konumu ekleyebilir ya da ekranı geçebilir. Ek bilgi aynı bildirim kimliğine kaydedilir ve operatöre gösterilir. İlk bildirim ve operatör incelemesi bu alanları beklemez. Demoda gerçek hasta kimliği veya sağlık geçmişi girilmez.
2. **Aday olayları bul.** Örnek başlangıç parametreleri 100 metre ve 5 dakikadır. Eşikler senaryo testine aittir ve sonuçlarla birlikte kaydedilir. Yalnızca açık olaylar adaydır. Zaman karşılaştırması olayın son bildiriminin kayıt zamanına göre yapılır. Olay türü ve konum kesinliği operatöre bağlam sağlar. Eksik konumda çağrı kaydı korunur ve operatör incelemesi devam eder.
3. **Kararı operatöre bırak.** Operatör çağrıyı açık olaya bağlayabilir, yeni olay açabilir veya incelemede tutabilir. Aynı kişi tekrar bildirim yaparsa yeni bilgi eklenebilir. Sonradan yanlış bağlantı saptanırsa ilişki düzeltilir, önceki karar ve gerekçe geçmişte tutulur. Yakınlık tek başına asılsız ihbar, düşük öncelik veya çağrı reddi gerekçesi olamaz.
4. **Atamayı ve rotayı değerlendir.** Sorgu müsait ambulans adaylarını listeler. Kuş uçuşu yakınlığı bir ön eleme ölçütüdür. Operatör seçimi sonrası yalnızca seçilen ambulans ve olaya ait, doğru yönde bağlanan aday rotalar karşılaştırılır. Senaryo anındaki kapanmalar uygulanır. Kapanma durumu bilinmeyen rota doğrulama gerektirir. Açık aday yoksa bu sonuç açıkça gösterilir.
5. **Ekip bilgilerini göster.** Vaka kartı yalnızca aktif atamaya bağlı ve örnek hasta eşleşmesi doğrulanmışsa açılır. Bildiren kişi hasta olarak varsayılmaz. Kartın bulunmaması çağrı ve rota akışını durdurmaz. Kart görüntüleme ve atama değişiklikleri kayda alınır.

## 5. Veri modeli ve bütünlük

| Varlık | İşlev ve ilişki |
| --- | --- |
| Çağrı | Bildirim zamanı, olay noktası, konum kesinliği, isteğe bağlı yardım istenen kişi seçeneği ve kısa açıklama. Değerlendirme öncesinde olay bağlantısı boş olabilir. |
| Olay | Olay noktası, türü, açılış zamanı ve durumu. Bir olaya birden fazla çağrı bağlanabilir. |
| Çağrı Kararı | Çağrının bağlanma, ayrılma veya yeni olay açma geçmişi. Her karar örnek operatör kimliği, zaman ve gerekçeyle saklanır. |
| Ambulans | Senaryodaki konum, konum zamanı ve müsaitlik durumu. |
| Görevlendirme | Olay, ambulans ve atama durumu. Bir ambulansın aynı anda birden fazla aktif ataması oluşması engellenir. |
| Yol Kesimi | Çizgi geometrisi, bağlantı uçları, geçiş yönü ve örnek süre. |
| Yol Kapanması | Yol kesimi ve başlangıç/bitiş zamanı. Kapanmalar başlangıç dâhil, bitiş hariç olarak sorgulanır. |
| Aday Rota | Belirli bir görevlendirmeye ait başlangıçtan olay yerine uzanan örnek güzergâh. Bir atamanın birden fazla adayı olabilir. |
| Rota Kesimi | Rotanın yol kesimlerini geçiş sırasıyla ve yönüyle bağlar. |
| Vaka Özeti | Olaya bağlı isteğe bağlı yapay vaka kartı. |
| Erişim Kaydı | Vaka kartı görüntüleme girişiminin rolü, zamanı ve sonucu. Sağlık içeriği burada tekrarlanmaz. |

Yabancı anahtarlar, zorunlu alanlar ve durum kısıtları şemada tanımlanır. Bir çağrının en fazla bir güncel olay bağlantısı olur ve gönderim kimliği benzersizdir. Bağlantı değişikliği ile karar kaydı tek işlemde yazılır. Aynı gönderim kimliğiyle yapılan yeniden deneme mevcut kaydı döndürür. Kullanıcının bilinçli olarak başlattığı yeni bildirim yeni bir kimlik alır. Ayrı kişilerce yapılan farklı bildirimlerin her biri korunur. Yol kesimi süreleri pozitif olmalı ve rota kesimleri birbirine bağlanmalıdır. Eksik veya eski konum, kapanma ve müsaitlik bilgisinin etkisi örneklerde ayrıca gösterilir.

## 6. Veri hazırlama ve CBS yöntemi

1. **Veri envanteri oluştur.** Her katman için kaynak, tarih, koordinat sistemi, geometri türü, yapay olup olmadığı ve yeniden paylaşım koşulunu kaydet. Seçilen pilot alanın paylaşım koşulları uygun sınır katmanını ekle. Koşullar doğrulanamazsa GitHub demosunda kendi oluşturduğumuz yaklaşık sınır ve yapay yol ağı kullanılır. Ders için belirli katmanların zorunlu olup olmadığı gerektiğinde öğretim elemanıyla netleştirilir.
2. **GeoPackage hazırla.** Nokta, çizgi ve alan katmanlarını tek dosyada tut. Shapefile ile karşılaştırmada çoklu katman depolamayı, alan adı ve türlerindeki esnekliği, dosya bütünlüğünü ve birlikte çalışabilirliği ele al. Katmanları QGIS DB Manager üzerinden PostGIS'e aktar.
3. **Geometriyi doğrula.** Verinin kaynak koordinat sistemini kontrol et. Mesafeleri metre birimli ortak bir projeksiyonda hesapla. Çalışma projeksiyonu pilot alan seçildiğinde belirlenir. Dönüşüm ve birim kontrolünü bilinen örnek noktalarla doğrula. Ölçülen yakınlığı haritada kuş uçuşu mesafe olarak etiketle.
4. **Yapay kayıtları üret.** Sabit tohumla yeniden üretilebilen örnekler ve elle hazırlanan sınır durumları kullan. PDF puanlama tablosuna göre hedef tablo başına en az 200 satırdır. Yapay senaryolar ilişkileri ve bütünlük kurallarını koruyacak şekilde üretilecektir. Gerçek yol ağına ilişkin kaynak ve örnek senaryo kayıtları belgelenir. Senaryo testleri için bazı çağrılar bir olaya bağlı, bazıları incelemede ve bazıları yaklaşık konumlu olur. Veriler gerçek kişilerden veya gerçek çağrı geçmişinden türetilmez.
5. **İncelemeyi yeniden çalıştırılabilir tut.** Şema, veri üretimi, mekânsal sorgular ve özet sonuçlar sürümlenir. Veri kaynağı, eşikler, senaryo zamanı ve beklenen sonuç raporda kayıt altına alınır. Kamuya açık repo için yalnızca paylaşılabilir örnek verileri ve proje belgelerini kullan.

## 7. PostGIS sorguları ve değerlendirme

| Sorgu | Çıktı ve değerlendirme |
| --- | --- |
| S1 · Aday olaylar | Yeni çağrıya zaman ve mesafe bakımından yakın açık olaylar; her adayın uzaklığı, zaman farkı ve konum kesinliği. |
| S2 · Olayın bildirimleri | Olayla ilişkili çağrılar ve son kararlar; ek bilgi ve bağlantı düzeltmelerinin izlenmesi. |
| S3 · Ambulans adayları | Müsait örnek ambulansların olay noktasına mesafe sırası ve konum verisinin zamanı. |
| S4 · Kapanmadan etkilenen rotalar | Senaryo anında kapalı olan veya durumu belirsiz kesimleri kullanan adaylar ve nedenleri. |
| S5 · Kullanılabilir rotalar | Geçerli ve açık adayların tahmini süre sırası; hiçbir açık aday yoksa açıklamalı sonuç. |

Sonuçlar için beklenen/elde edilen karşılaştırması hazırlanır. Bilinen aynı olay ve ayrı olay çiftlerinde doğru aday, fazladan aday ve kaçırılan aday sayıları raporlanır. Eşik değerleri sınır örnekleriyle karşılaştırılır. Rota değerlendirmesinde açık/kapalı sınıflandırması ve süre sırası test edilir. Eşit sürelerde rota kimliğiyle tutarlı sıralama kullanılır. Bu değerlendirme yapay senaryoya özgüdür.

## 8. Riskler ve kabul ölçütleri

| Risk | Önlem ve geçme koşulu |
| --- | --- |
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

### Gerçek sistem düşünülürse

Sağlık verileri 6698 sayılı Kanun'un 6. maddesi kapsamında özel nitelikli kişisel veridir. Gerçek bir uygulamada kurumun işleme şartını, işlemenin amacını, kapsamını ve yetki sınırlarını belirlemesi gerekir. 4. maddedeki amaçla bağlantılı, sınırlı ve ölçülü işleme ile amaç için gerekli süre kadar saklama ilkeleri veri tasarımına yön verir. Sağlık verisine erişim ayrıca hizmetin bağlamı ve Kişisel Sağlık Verileri Hakkında Yönetmelik açısından değerlendirilir. Acil durum, prototip varsayımı olarak bütün sağlık geçmişine erişim yetkisi vermez.

Gerçek uygulamaya geçiş için yetkili kurum değerlendirmesi, rol bazlı ve olayla sınırlı erişim, erişim kayıtlarının denetimi, güncel bilgi doğrulaması, saklama ve silme planı, güvenlik önlemleri, olay müdahale süreci ve üçüncü taraf veya yurt dışı aktarımı varsa bunun ayrıca hukuki değerlendirmesi gerekir. Eğitim tasarımı bu konuları gereksinim olarak belgeler. Gerçek kurum entegrasyonu ve mevzuata uygunluk onayı ayrı çalışmalardır.

- [KVKK – Özel Nitelikli Kişisel Verilerin İşlenmesine İlişkin Rehber](https://www.kvkk.gov.tr/Icerik/8184/Ozel-Nitelikli-Kisisel-Verilerin-Islenmesine-Iliskin-Rehber)
- [KVKK – Kişisel verilerin işlenmesindeki genel ilkeler](https://www.kvkk.gov.tr/SharedFolderServer/CMSFiles/d077b665-66b6-4615-975a-249f93e084ba.pdf#page=13)
- [Resmî Gazete – Kişisel Sağlık Verileri Hakkında Yönetmelik](https://resmigazete.gov.tr/eskiler/2019/06/20190621-3.htm)

## 10. Demo ve teslim planı

Demo üç çağrıyla başlar. İlk iki bildirim spor salonundaki aynı olaya aittir. Üçüncü çağrı yakın konumdaki farklı bir olayı bildirir. Operatör kararları sistemde görünür. Yol kapanması ilk rotayı eler ve açık alternatif haritada gösterilir. Atanan ekip kısa, yapay vaka kartını açabilir. İkinci bir denemede bütün rotalar kapatılarak boş sonuç gösterilir.

| Tarih | Teslim ve kontrol |
| --- | --- |
| 8 Aralık | GitHub deposu erişilebilir. Problem, BM amacı, çalışma alanı, paydaşlar, etik-hukuki değerlendirme ve gereksinimler README'de yer alır. |
| 15 Aralık | ER diyagramı ve üç ek diyagram tamamlanır. Ek diyagramlar kullanım senaryosu, sıralama ve durum makinesidir. |
| 22 Aralık | GeoPackage–Shapefile karşılaştırması, PostGIS aktarımı, tablo başına en az 200 satır hedefi ve en az beş sorgunun örnek sonuçları hazır olur. |
| 27 Aralık 23.59 | En fazla 10 sayfalık rapor, proje bağlantısıyla birlikte Hadi'ye yüklenir. |

[Ekran yerleşimi ve örnek akış taslağı](TASARIM_TASLAGI.md)

## 15 Aralık teslimi · Gereksinimler II ve diyagramlar

| Gereksinim | Kabul ölçütü |
| --- | --- |
| G2-01 · Tek tuşla dijital bildirim | Sunucu kaydı onayladığında alındı mesajı görünür. Aynı gönderim kimliğiyle yeniden deneme ikinci kayıt oluşturmaz. |
| G2-06 · Gönderim sonrası ek bilgi | Form atlanabilir. Onaylanan bildirime eklenen açıklama veya konum aynı kimlikle operatöre ulaşır. Kayıt sayısı artmaz. |
| G2-02 · Operatör değerlendirmesi | Konum eksik olsa bile bildirim kuyruğa düşer. Aday eşleşme tavsiye olarak gösterilir ve kullanıcı bilgisi üzerinden ret uygulanmaz. |
| G2-03 · Olay ve karar geçmişi | Operatör mevcut olaya bağlayabilir, yeni olay açabilir veya bağı ayırabilir. Karar geçmişi ve çağrı kaydı korunur. |
| G2-04 · Görevlendirme ve rota | Aktif görev çakışması engellenir. Rotaya ilişkin sorgular atama bağlamında çalışır. Açık rota kalmadığında sonuç açıkça gösterilir. |
| G2-05 · Ekip erişimi | Görev ayrıntılarına aktif ataması olan ekip erişebilir. İsteğe bağlı yapay vaka kartı, eşleşme doğrulandığında açılır. |

- [ER diyagramı · 11 varlık](ER_CAGRI_OLAY.mmd)
- [Kullanım senaryosu · üç aktör](USE_CASE_ACIL_CAGRI.mmd)
- [Sıralama · bildirimden rota sorgusuna](SEQUENCE_CAGRI_ROTA.mmd)
- [Durum makinesi · dijital bildirimin yaşam döngüsü](STATE_MACHINE_DURUMLAR.mmd)

PDF değerlendirmesi için gerçek bir yol veri seti rota senaryosuna entegre edilecek. İlgili bir Scopus makalesi ve tasarıma etkisi belgelenecek. BM Amaç 3 bağlantısı, seçilecek resmî göstergenin ölçümüne katkı ve simülasyonun sınırlarıyla açıklanacak.
