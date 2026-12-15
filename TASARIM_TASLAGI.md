# Ambulans yönlendirme prototipi tasarım taslağı

Pilot çalışma alanı daha sonra belirlenecek. Taslak, çağrı operatörünün ve görevlendirilen ambulans ekibinin aynı olayı kendi ekranlarında nasıl takip edeceğini gösterir.

> Bu belge ekran maketini ve örnek akışı gösterir. Güncel kapsam, veri modeli ve kabul ölçütleri için [README](README.md) geçerlidir.

## Bildirim gönderen kullanıcı ekranı

Kullanıcı **Acil Bildirim Gönder** düğmesine dokunur. Dijital bildirim operatör kuyruğuna düşer. Ekran, sunucu onayıyla “Bildirim alındı” gösterir. Bağlantı sorunu olduğunda aynı gönderim güvenle yeniden denenebilir. Konum yoksa bildirim kaydedilir ve operatöre konum eksik olarak gösterilir.

**Bildirim alındı** mesajından sonra “Kimin için?” (Kendim için / Başka biri için / Belirtemiyorum), “Ne oldu?” ve olay konumu alanları isteğe bağlı olarak gösterilir. Kullanıcı **Ek bilgiyi gönder** veya **Geç** seçeneğini kullanabilir. Ek bilgiler aynı bildirimde görünür ve operatörün ilk bildirimi incelemesini bekletmez. Örnek açıklama: “Spor salonu girişinde biri yere düştü.” Gerçek kimlik veya sağlık geçmişi alanı bulunmaz.

## Operatör ekranı

```text
┌────────────────────┬─────────────────────────┬─────────────────────┐
│ Gelen çağrılar     │ Olay haritası           │ Seçili çağrı        │
│ 14.02 Spor salonu  │ ● Açık olay             │ Olası eşleşme       │
│ 14.04 Spor salonu  │ ○ Yeni çağrı            │ Spor salonu olayı   │
│ 14.05 Yakın bina   │ × Kapalı yol            │ [Olaya bağla]       │
│                    │ ━ Açık aday rota        │ [Ayrı olay aç]      │
└────────────────────┴─────────────────────────┴─────────────────────┘
```

Operatör bir çağrıyı seçince harita konuma odaklanır ve yakın zamandaki açık olayların uzaklığı, zamanı ve kısa açıklaması görünür. Operatör eşleşmeyi inceleyip karar verir. Ek bilgi varsa mevcut olay kaydına ekleyebilir ve görevlendirilen ekip bu bilgiyi görebilir.

## Ambulans ekibi ekranı

Sol tarafta olay konumu, kapalı yol ve seçilen güzergâh görünür. Sağ tarafta senaryoya ait süre tahmini ile varsa yapay vaka kartı görülür. Kart yalnızca aktif ataması bulunan ekip için ve örnek hasta eşleşmesi doğrulandığında açılır. Görüntüleme işlemi kayda alınır.

## Sunum akışı

1. Spor salonundan gelen ilk çağrı için operatör bir olay açar.
2. İkinci çağrı aynı olayın yakınında görünür. Operatör bildirimi inceleyip ilk olaya bağlar.
3. Yakın binadan gelen çağrı için operatör ayrı bir olay açar.
4. Ekip atandığında ilk aday güzergâhın kapalı yol kesiminden geçtiği gösterilir. Haritada açık alternatif ve örnek seyahat süresi belirir.
5. Ekip, atanmış olayın vaka özetini açar ve hazırlık listesini işaretler.

## Veritabanı taslağı

Güncel varlık listesi ve ilişkiler [README'deki veri modeli](README.md#5-veri-modeli-ve-bütünlük) bölümündedir. Maket, özellikle çağrı–olay ilişkisinin operatör kararıyla kurulmasını, ambulansın görevlendirilmesini ve aday rotaların yol kapanmalarına göre karşılaştırılmasını gösterir.

## İlk prototipin sınırı

Demo için küçük bir yol ağı, iki veya üç önceden tanımlı rota ve yapay çağrı kayıtları kullanılacak. Haritada yakın çağrılar ve rota durumu iki ayrı kararı destekler. Sonraki tasarım aşamasında bu taslak üzerinden ER, kullanım senaryosu, sıralama ve durum makinesi diyagramları çizilecek.

## Doğrulama senaryoları ve başarı ölçütleri

| Durum | Beklenen davranış |
| --- | --- |
| Aynı olay iki kişi tarafından bildiriliyor | Sistem açık olayı aday olarak gösterir. Operatör onayıyla iki çağrı da aynı olaya bağlanır ve iki kayıt korunur. |
| Yakın konum ve zamanda ayrı bir acil olay oluşuyor | Operatör bildirimi ayrı olay olarak açabilir. Sistem yakınlık nedeniyle çağrı veya ekip ataması üzerinde otomatik karar vermez. |
| Aynı kişi durum değişikliğini bildiriyor | Operatör yeni bilgiyi açık olaya ekleyebilir. Yeni bildirim ayrı kayıt olarak korunur. |
| Yanlış eşleşme operatörce fark ediliyor | Operatör çağrıyı ayırabilir ve düzeltme geçmişi tutulur. |
| Konum yaklaşık veya eksik | Ekran, konum bilgisinin kesinliğini belirtir. Konum eksikse eşleşme uyarısı üretmeden operatör incelemesine izin verir. |
| Bir rota kapalı, diğer rota açık | Sistem kapalı rotayı işaretler ve açık adaylar arasından tahmini süresi en düşük olanı gösterir. |
| Bütün aday rotalar kapalı | Ekran kullanılabilir aday rota bulunmadığını gösterir. |
| Bildiren farklı bir kişi veya hasta bilgisi belirsiz | Çağrı akışı devam eder. Yanlış kişiye ait vaka kartı açılmaz. |

### PostGIS doğrulaması

1. Yeni çağrı için yakın konum ve zamandaki açık olayları getir.
2. Mevcut bir olaya bağlı çağrıları zaman ve olay konumuna uzaklıklarıyla listele.
3. Olay konumuna yakın, müsait ambulans adaylarını getir.
4. Olay zamanı itibarıyla kapalı kesim kullanan aday rotaları bul.
5. Açık adayları tahmini süreye göre sırala. Açık aday bulunmayan olayı ayrı bir sonuçla göster.

Deneme verisinde metre birimli uygun bir koordinat sistemi ve açıkça belgelenmiş örnek zaman/mesafe eşikleri kullanılacaktır. Eşikler test verisi içindir. Güzergâh süreleri simülasyon değerleridir. Ödevdeki en az 200 yapay kayıt, çağrı ve olay örnekleri ağırlıklı olacak şekilde ilişkili tablolara dağıtılacaktır. Sonuç tablosu, her örnek için beklenen ve elde edilen sonucu gösterecektir.
