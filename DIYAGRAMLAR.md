# Diyagramlar

Bu sayfadaki dört çizim aynı senaryoyu farklı açılardan gösterir. Her bağlantıdan vektör görseli tam boy açılabilir. Mermaid kaynakları düzenlenebilir.

## 1. ER diyagramı · Hangi veriler birbiriyle bağlı?

![On üç varlık içeren ER modeli](assets/diyagram/ER_CAGRI_OLAY.svg)

**Çalışma Bölgesi** çağrı, olay, ambulans ve yolların coğrafi kapsamını belirler. **Kullanıcı** bildirim sahibini, işlemi yapan kişiyi ve ekip erişimini görünür kılar. **Görevlendirme** atama ve varış zamanlarını tutar. Önce **Bildirim → Olay** bağlantısını izle. Bir bildirim inceleme sırasında bir olaya bağlı olmayabilir. Bir olay birden çok bildirimi barındırabilir. **Operatör Kararı** önceki ve yeni olay bağlarını, ayrıca iptal talebini ve şüpheli bildirim incelemesini kaydeder. İşlem rolü, karar türü ve inceleme sonucu ayrı alanlardır. Ardından **Olay → Görevlendirme → Aday Rota → Rota Adımı** zincirini izle. **Yol Kapanması** ilgili yol kesimine bağlıdır. **Yapay Vaka Kartı** isteğe bağlı ve olay başına en çok bir tanedir. PK birincil, FK yabancı, UK benzersiz anahtarı gösterir. Karga ayağı birden çok kaydı, daire isteğe bağlı bağlantıyı gösterir. Önceki ve yeni olay için aynı varlığa giden iki yabancı anahtar, görselde tek bağlantı etiketiyle gruplanmıştır.

[Görseli aç](assets/diyagram/ER_CAGRI_OLAY.svg) · [Mermaid kaynağı](ER_CAGRI_OLAY.mmd)

## 2. Kullanım senaryosu · Kim ne yapıyor?

![Bildiren, operatör ve ekip rollerinin sistem içindeki eylemleri](assets/diyagram/USE_CASE_ACIL_CAGRI.svg)

Koyu kutular sistemin dışındaki üç rolü, açık oval kutular her rolün yapabileceği işleri gösterir. Bildiren ilk kaydı oluşturur veya ondan sonra ek bilgi verir. Bildiren ayrıca yanlış dokunma için iptal talebi verebilir. Operatör bildirimi değerlendirir, iptal ve şüphe incelemesini yapar, ambulansı atar. Ekip kendi aktif görevinin bilgilerini görür. Çizgiler rol ile eylem arasındaki ilişkiyi gösterir.

[Görseli aç](assets/diyagram/USE_CASE_ACIL_CAGRI.svg) · [Mermaid kaynağı](USE_CASE_ACIL_CAGRI.mmd)

## 3. Sıralama · Mesajlar hangi sırayla gidiyor?

![İlk kayıt, isteğe bağlı güncelleme ve ekip ataması arasındaki mesaj akışı](assets/diyagram/SEQUENCE_CAGRI_ROTA.svg)

Üstten alta oku. İlk bölüm kayıt onayını ve onay gelmezse tekrar denemeyi gösterir. İlk kayıt onaylandıktan sonra ek bilgi girişi operatör incelemesiyle paralel ilerleyebilir. Ek bilgi onaylanmasa da ilk bildirim korunur. İptal talebi mevcut kayda yazılır. Şüphe incelemesi ayrı bir gerekçeli karar olarak kaydedilir. Rota sorgusu ambulans atamasından sonra gelir. Veritabanına erişim uygulama üzerinden yapılır.

[Görseli aç](assets/diyagram/SEQUENCE_CAGRI_ROTA.svg) · [Mermaid kaynağı](SEQUENCE_CAGRI_ROTA.mmd)

## 4. Durum makinesi · Bir bildirim hangi aşamalardan geçiyor?

![Onay bekleniyor, incelemede, olaya bağlı ve kapalı durumları](assets/diyagram/STATE_MACHINE_DURUMLAR.svg)

Siyah nokta başlangıçtır. Operatör incelemesi ilk kayıt onayından sonra başlar. İlk onay alınmazsa aynı gönderim yeniden denenir. Açık bir bildirime ek bilgi yazmak, bildirimi bulunduğu durumda bırakır. Yanlış bağlantı ayrılınca bildirim yeniden incelemeye döner. İptal talebi ve inceleme sonucu, bildirim durumuna paralel tutulan kayıtlardır. Yalnızca operatörün kapatma kararı veya bağlı olayın kapanması, bildirimi Kapalı durumuna geçirir.

[Görseli aç](assets/diyagram/STATE_MACHINE_DURUMLAR.svg) · [Mermaid kaynağı](STATE_MACHINE_DURUMLAR.mmd)
