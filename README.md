# Gourmet

Gourmet, kişisel yemek deneyimlerini mekan, ziyaret, puan ve notlarla saklayan yerel Flutter uygulamasıdır. Bu sürüm, veri yapıları ve mobil programlama dersi için çalışan bir V0.1 demosudur.

## Çalışan özellikler

- Yerel demo kullanıcıları: Eda Demir ve Mert Kaya arasında geçiş
- Her kullanıcı için otomatik ve tekil `My List`
- Kişisel ve ortak koleksiyonların listelenmesi; yeni koleksiyon oluşturma
- Mekan, ziyaret, beş kategori puanı, not ve isteğe bağlı yemek puanı kaydı
- Koleksiyon içinde ziyaret geçmişi, puana/tarihe göre sıralama ve gün arama
- Kişisel log silme ve LIFO geri alma
- Trie ile mekan ve yemek prefix araması; Türkçe karakter normalizasyonu
- Denenecek mekanlar (wishlist)
- Yerel ortak koleksiyon davetlerini geliş zamanına göre listeleme
- Ağırlıklı demo mahalle grafında Dijkstra ile en kısa yürüyüş rotası
- Şema sürümlü JSON içe/dışa aktarma için pano ve dosya seçenekleri

## Mimari

Akış küçük ve anlaşılır tutulur:

`UI → Cubit → Repository → SQLite`

- Widget'lar SQL sorgusu çalıştırmaz.
- Repository SQLite işlemlerini yapar.
- Cubit UI durumunu ve algoritma çağrılarını yönetir.
- Modeller immutable alanlara sahiptir.

## Kurulum

```bash
flutter pub get
flutter run
```

Masaüstünde SQLite için `sqflite_common_ffi`, Android/iOS'ta `sqflite` kullanılır.

## Veri yapıları ve algoritmalar

| Yapı/algoritma | İşlem ve uygulamadaki kullanım | Zaman | Ek alan |
| --- | --- | --- | --- |
| Trie | İsim ekleme | O(L), ortalama | En fazla O(L) yeni düğüm |
| Trie | Mekan/yemek önek araması ve sonuç toplama | O(L + T + R), ortalama | O(H + R) |
| Quick Sort | Logları genel puana göre sıralama | Ortalama O(n log n), kötü O(n²) | O(n) kopya ve ortalama O(log n), kötü O(n) çağrı yığını |
| Merge Sort | Logları ziyaret tarihine göre sıralama | O(n log n) | O(n) |
| Binary Search | Sıralı loglarda seçilen gün ve sonuçların kopyalanması | O(log n + k) | O(k) |
| Stack | Silinen kişisel değerlendirmeleri push/pop ile tutma | İşlem başına amortize O(1) | O(s) toplam |
| Queue | Davetleri enqueue/dequeue ile listeye aktarma | İşlem başına amortize O(1); tek dequeue kötü durumda O(q) | O(q) toplam |
| Graph | Yol ağını komşuluk listesiyle kurma | O(V + E) | O(V + E) toplam |
| Min-heap | Rotada aday ekleme / en küçüğü çıkarma | O(log h), ekleme amortize | O(h) toplam |
| Dijkstra + min-heap | En kısa demo yürüyüş rotası ve yolun çıkarılması | O(V + E log(E + 1)) | O(V + E) |

`n`: log sayısı; `L`: anahtar/önek uzunluğu; `T`: öneğin alt ağacında gezilen düğüm sayısı; `R`: döndürülen değer sayısı; `H`: sonuç toplama sırasında gezilen en uzun dal; `k`: seçilen güne ait log sayısı; `s`: stack'teki kayıt sayısı; `q`: kuyruktaki davet sayısı; `h`: heap'teki aday sayısı; `V` ve `E`: grafın düğüm ve kenar sayılarıdır. Trie süreleri hash tablosu ve küme işlemlerinin ortalama maliyetini varsayar. Trie'nin toplam alanı saklanan düğüm ve değer sayısına bağlıdır.

Binary Search süresi verinin zaten tarihe göre sıralı olduğunu varsayar; ilk sıralama ayrıca Merge Sort ile O(n log n) zaman ve O(n) alan gerektirir. Ekranda sonuçları ters sıraya çevirmek ayrıca sonuç sayısı kadar zaman ve alan kullanır. Stack maliyetleri yalnızca bellekteki yapıya aittir; veritabanında silme ve geri yükleme bunlara dahil değildir.

Queue, baş indeksi ve periyodik sıkıştırma kullanır. Davetler önce veritabanından oluşturulma zamanına göre alınır, ardından kuyruktan aynı sırada gösterim listesine aktarılır; bir daveti seçme ve yanıtlama sırası zorlanmaz. Aynı zaman damgasına sahip davetler için sorguda ayrıca bir sıralama anahtarı tanımlı değildir. Veritabanı sorgusunun maliyeti kuyruk işlem maliyetine dahil değildir.

Dijkstra uygulaması, mevcut heap kaydını güncellemek yerine daha iyi uzaklıklar için yeni kayıt ekler ve eski kayıtları çıkarırken atlar. Bu yüzden heap O(E) kayıt içerebilir. Yolun oluşturulması en fazla O(V) sürer; grafın ilk kurulumu ayrıca O(V + E) zaman ve alan gerektirir.

## Sınırlar

- Gerçek kullanıcı hesabı, backend, push bildirimi, GPS veya navigasyon yoktur.
- Harita yalnızca simülasyondur; yürüyüş dakikaları gerçek yol verisi değildir.
- JSON ekranında pano ve dosya seçici seçenekleri bulunur; dosya işlemlerinin kullanılabilirliği hedef platformda ayrıca doğrulanmalıdır.
- Ortak ziyaretlerde kişisel review'lar ayrıdır; bu demo ortak daveti yerel SQLite üzerinde işler.

## Test

```bash
flutter analyze
flutter test
```

Algoritmalar için Trie, Stack, Queue, sıralama/Binary Search ve Dijkstra birim testleri `test/` altındadır.
