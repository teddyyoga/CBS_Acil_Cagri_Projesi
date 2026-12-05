# Ambulans yönlendirme prototipi tasarım taslağı

Çalışma alanı Beytepe Kampüsü ve yakın çevresidir. Taslak, çağrı operatörünün ve görevlendirilen ambulans ekibinin aynı olayı kendi ekranlarında nasıl takip edeceğini gösterir.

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

Sol tarafta olay konumu, kapalı yol ve seçilen güzergâh görünür. Sağ tarafta tahmini varış süresi, yapay vaka özeti ve ekip tarafından işaretlenebilen örnek hazırlık listesi yer alır. Vaka özeti yalnızca atanan ekip için görünür. Özetin görüntülenmesi erişim kaydına yazılır.

## Sunum akışı

1. Spor salonundan gelen ilk çağrı için operatör bir olay açar.
2. İkinci çağrı aynı olayın yakınında görünür. Operatör bildirimi inceleyip ilk olaya bağlar.
3. Yakın binadan gelen çağrı için operatör ayrı bir olay açar.
4. Ekip atandığında ilk aday güzergâhın kapalı yol kesiminden geçtiği gösterilir. Haritada açık alternatif ve örnek seyahat süresi belirir.
5. Ekip, atanmış olayın vaka özetini açar ve hazırlık listesini işaretler.

## Veritabanı taslağı

| Varlık | Tuttuğu bilgi ve ilişkisi |
| --- | --- |
| Çağrı | Bildirim zamanı, bildirilen konum, kısa açıklama ve varsa bağlı olay |
| Olay | Doğrulanan konum, durum ve varsa atanan ambulans. Birden fazla çağrı aynı olaya bağlanabilir. |
| Ambulans | Başlangıç konumu ve müsaitlik durumu |
| Rota | Bir olay için aday güzergâh ve örnek seyahat süresi |
| Yol Kesimi | Yol geometrisi ve kapanma durumu |
| Rota Kesimi | Bir rotanın geçtiği yol kesimleri ve geçiş sırası |
| Vaka Özeti | Bir olaya ait yapay özet ve örnek hazırlık maddeleri |
| Erişim Kaydı | Vaka özetine hangi ekip üyesinin ne zaman eriştiği |

## İlk prototipin sınırı

Demo için küçük bir yol ağı, iki veya üç önceden tanımlı rota ve yapay çağrı kayıtları kullanılacak. Haritada yakın çağrılar ve rota durumu iki ayrı kararı destekler. Sonraki tasarım aşamasında bu taslak üzerinden ER, kullanım senaryosu, sıralama ve durum makinesi diyagramları çizilecek.
