# Acil bildirim ve ambulans rota simülasyonu · Ekran tasarımı

Bu taslak üç rolün aynı yapay olayı nasıl takip ettiğini gösterir. Görseller statik arayüz maketidir. Tasarım birden fazla çalışma bölgesine uyarlanabilir. İlk demo için Ankara ve Seattle’dan küçük pilot alanlar seçilecek. Haritalardaki çizgiler, noktalar, süreler ve açıklamalar öğretim amaçlı örneklerdir.

## 1. Bildirim gönderen kullanıcı

![Tek tuşla gönderim ve onaydan sonra açılan isteğe bağlı form](assets/ekran/kullanici.svg)

Soldaki ekran ilk bildirimi tek dokunuşla gönderir. Sağdaki ekran, sunucu kaydı onayladıktan sonra açılır. **Bildirim alındı**, kaydın operatör kuyruğuna girdiğini bildirir. Görevlendirme durumu ayrı bir bilgidir. İlk gönderim onayı gelmezse arayüz **Gönderim doğrulanamadı · Tekrar dene** durumunu gösterir. Tekrar aynı gönderim kimliğiyle yapılır.

**Kimin için?** alanı **Kendim için**, **Başka biri için** veya **Belirtemiyorum** seçeneklerini sunar. **Ne oldu?** alanı kısa olay açıklamasına, **Olay konumu ekle** haritada isteğe bağlı bir konum işaretlemeye ayrılır. Form boş geçilebilir. Bilgiyi kaydetme ayrı onay alır. Onay gelmezse ilk bildirim geçerliliğini korur ve kullanıcı ek bilgiyi tekrar gönderebilir. Ek bilgi yalnızca aynı bildirimin sahibi olan oturumdan ve bildirim açıkken kabul edilir.

Bu sıra, tek tuşlu gönderimi korur ve ayrıntıları kullanıcı hazır olduğunda alır. Arayüzde kimlik, telefon, teşhis veya sağlık geçmişi alanı bulunmaz. Demo formu yalnızca yapay örnek metin ve konumlarla kullanılır. Bir alanın boş bırakılması ile açıkça **Belirtemiyorum** seçilmesi ayırt edilir.

**Yanlışlıkla gönderdim** seçeneği formun altında yer alır. Kullanıcı talebi onayladığında sunucudan **İptal talebi iletildi** geri bildirimi gelir. Onay gelmezse ekranda talebin doğrulanamadığı belirtilir. Kullanıcı yalnızca kendi açık bildirimi için talep oluşturabilir. Kayıt operatör kararı bekler.

## 2. Operatör

![Bildirim kuyruğu, şematik harita ve seçili bildirimin karar paneli](assets/ekran/operator.svg)

1. **Kuyruk** her bildirimi ayrı satırda tutar. Sonradan eklenen bilgi yeni satır açmak yerine ilgili bildirimi **Yeni ek bilgi** olarak işaretler.
2. **Harita** kullanıcının bildirdiği konumu ve varsa operatörün doğruladığı olay noktasını farklı simgelerle gösterir. Aday eşleşmenin 42 metre ve 2 dakika farkı maket örneğidir. Eksik konumda kayıt kuyrukta kalır. Sonradan konum gelirse operatör aday aramasını yeniden çalıştırabilir.
3. **Karar paneli** kullanıcı beyanını ve güncelleme saatini gösterir. Operatör mevcut olaya bağlayabilir, ayrı olay açabilir veya incelemeye devam edebilir. Yeni ek bilgi bu kararı, doğrulanmış olay noktasını veya ambulans atamasını otomatik değiştirmez. Operatör olay için gerekli özeti gözden geçirip ekip görünümüne aktarır.

**İptal ve inceleme işlemleri.** Kuyruk, iptal talebini ilgili bildirimde gösterir. Operatör **İptal talebini incele** ekranında bağlı diğer bildirimleri ve aktif görev durumunu görür. **Şüpheli bildirimi incele** seçeneği gerekçe ve bulgu ister. İnceleme açmak ile bildirimi kapatmak farklı işlemlerdir. Örneğin bir olay noktasında ekip bulguya ulaşmazsa sonuç **doğrulanamadı** olabilir. Bu gözlem tek başına kasıt kararı için yeterli değildir.

## 3. Görevlendirilen ambulans ekibi

![Aktif görevin rota seçenekleri ve kilitli vaka kartı](assets/ekran/ekip.svg)

Harita olay konumunu, kapalı kesimi ve kullanılabilir adayı gösterir. **6 dk** senaryonun örnek süresidir. Rota A, kapanma nedeniyle elenmiştir. Açık aday bulunamazsa kartta bu durum ve elenme gerekçesi yazıyla gösterilir.

Görev ayrıntılarını aktif ataması olan ekip görür. Kullanıcı açıklaması, operatörün görev için paylaştığı kısa olay özeti üzerinden aktarılır. İsteğe bağlı yapay vaka kartı, örnek hasta eşleşmesi doğrulanana kadar kilitli kalır. Bildiren kişi ile olaydan etkilenen kişi farklı olabilir. Kart kilitliyken rota ve görev ekranı kullanılabilir. Kart erişim kaydında zaman, rol veya ekip ve sonuç tutulur.

İptal talebi ekip görevini kendiliğinden değiştirmez. Aktif göreve ilişkin değişiklik, operatörün ayrı kararı sonrası ekip ekranına iletilir.

Uygulama tasarımında görevli ekip varışı **Olay yerine ulaştık** işlemiyle kaydeder. Operatör, atama ve varış saatini, aradaki süreyi ve bölgeye ait günlük, haftalık ve aylık özetleri görebilir. Açık rota için gösterilen tahmin, kaydedilmiş varış süresinden ayrı tutulur.

## Görsel dil ve erişilebilirlik

- Gönderim ve kaydetme düğmeleri aynı sırada, her ekranın başlığı ilk bakışta görünür. İlk ve ikinci onay mesajları kendi işlemlerini adlandırır.
- Lacivert metin ve açık zemin okunabilirlik içindir. Simgeler, çizgi tipleri ve etiketler yeşil/kırmızı ayrımını destekler. Olası eşleşme, doğrulanmış olay ve kapalı rota farklı biçimlerde gösterilir.
- Uygulama geliştirilirken tuşların klavyeyle kullanılabilmesi, görünür odak, ekran okuyucuda anlaşılır alan etiketleri ve durum geri bildirimi ile dar ekranda tek sütun düzeni doğrulanır.

## Demo sırası ve tasarımın dayanakları

1. B-103 ilk olay olarak açılır. B-104 tek tuşla gelir, operatör hemen görür. B-104'e açıklama eklenince aynı satır güncellenir.
2. Operatör B-104'ü aynı olaya bağlar. Yakındaki üçüncü bildirim ayrı bir olay açar. Bir yanlış eşleşme örneğinde bağ ayrılır ve karar geçmişi korunur.
3. Ambulans atanır. Kapalı yoldan geçen rota elenir. Açık aday yoksa ekranda sonuç belirtilir.
4. Ekip olay özetini görür. Yapay vaka kartı ayrı bir yetki ve örnek eşleşme kontrolüyle açılır.

5. Yanlış dokunma örneğinde kullanıcı iptal talebi yollar. Operatörün kararı görünür ve diğer bildirimlerin kendi akışında kaldığı gösterilir.
6. Açık kanıt içeren yapay bir kasıt senaryosu, yeni bilgi veren meşru bir tekrar bildirimle karşılaştırılır.

[Veri modeli ve kabul ölçütleri](README.md#5-veri-modeli-ve-bütünlük) · [Dört diyagram ve okuma rehberi](DIYAGRAMLAR.md)
