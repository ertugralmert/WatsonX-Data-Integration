# 03 · Demo Verisi — Bilinçli Kusurların Demo Eşlemesi

> `03_Demo_Verisi_Kurulumu.sql` içindeki her **bilinçli bozukluk** bir demoya ve bir müşteri sorusuna bağlı.
> Önce mevcut durumu doğrulama sorgusuyla gösterin, ardından çözümü DataStage'de uygulayın.
> Beklenen sayılar, demo dokümanındaki koşu loglarıyla birebir aynıdır — sayılar tutuyorsa ortam doğru kurulmuştur.

| # | Bilinçli kusur / tasarım kararı | Soru | Demo | Anahtar mesaj |
|---|---|---|---|---|
| 1 | `Siparisler.Musteri_No` (alt çizgili) ≠ `Musteriler.MusteriID` — aynı bilgi, farklı ad | S2, S6, S13 | **Demo 3** | "Alt çizgi geçerli bir karakter, farklı isim de engel değil: Lookup'ın key expression alanı iki kolonu doğrudan eşliyor — kaynakta alias'a bile gerek yok." |
| 2 | `Sehir` NULL (MusteriID 8, Burak) | S12 | **Demo 1** (Peek'te görünür) + veri kalitesi anlatısı | "Peek çıktısında Sehir:NULL satırını görüyorsunuz — kirli veri kaybolmadı, görünür oldu. Kalite kuralı bağlarsak skoru düşürür ve ihlal listesine düşer." |
| 3 | Ankara'da tam **3** müşteri (Ahmet, Zeynep, Kerem) | S11 | **Demo 2** | "Filter yönteminde log 10 okunan satır gösteriyor, pushdown'da 3 — aynı sonuç, yedi satır ağdan hiç geçmedi." |
| 4 | `SiparisID 1013, Musteri_No = 999` — müşterisi olmayan sipariş (**canlı eklenir**, script bölüm 6) | S13 | **Demo 3** reject senaryosu | "Bu sipariş kaybolmadı; Lookup'ın reject çıkışında duruyor. Sessiz veri kaybı yok, denetlenebilir bir eşleşmeyenler kuyruğu var." |
| 5 | Hedef kolon adı `MusteriNo`, kaynakta `MusteriID` | S2 | **Demo 4** | "Invalid column name hatası kötü değil, öğretici: connector INSERT'i link şemasından üretir. Kaynak SQL'de alias + link şeması düzeltmesi ikisi birlikte gerekir." |
| 6 | `dbo.MusteriHedef` boş başlar; Append ikinci koşuda katlar (10 → 20) | S9 | **Demo 4** | "Append hafızasızdır. Table action = Truncate ile job idempotent oldu: kaç kez koşarsa koşsun sonuç 10." |
| 7 | `usp_HedefiTemizle` — girdisiz SP | S3 | **Demo 4** | "Girdisi olmayan prosedür için dummy input kurmuyoruz; connector'ın Before SQL alanına EXEC yazıyoruz." |
| 8 | `Email` kolonu **hedefte var, kaynakta yok** | — | **Demo 5** | "Auto-map zorunluluk değil: yalnız bağladığım kolonlar gitti, Email bilerek boş kaldı — seçici eşlemenin kanıtı." |
| 9 | `YuklemeZamani`, `KaynakJob` audit kolonları | S7 | **Demo 5** | "Her satır kendi kimliğini taşıyor: hangi job, ne zaman yükledi. Sorun çıkınca log aramıyoruz, tabloya soruyoruz." |
| 10 | Sipariş tutarları ROW_NUMBER senaryosuna göre dizildi (müşteri 1, 4 ve 9'un ikişer siparişi var) | — | **Demo 6** | "Her müşterinin siparişleri kendi içinde 1'den numaralandı — 1 = en pahalı sipariş. Hesabı veritabanı yaptı, motor değil." |
| 11 | `UPDATE ... Antalya WHERE MusteriID = 1` (**canlı**, script bölüm 6) | S3/İ2 | **Demo 7** | "Satır sayısı hâlâ 10 ama Ahmet artık Antalya — Merge sadece farkı işledi, veri katlanmadı." |
| 12 | Şehir listesi Ankara / İstanbul / İzmir | S5, S7, S8 | **Demo 8** | "Liste büyürse tur sayısı büyür, job aynı kalır. Türkçe İ bulgusunu da anlatın: parametre değerinde İstanbul'un İ'si XML'i kırdı, ASCII değerle iş temiz bitti." |
| 13 | `dbo.Musteriler_Tarihce` + Mehmet Kaya (MusteriID 3) İzmir → Ankara (**canlı**, script bölüm 6) | — | **Demo 11** | "UPDATE ezber bozar, SCD Type 2 hatırlar: eski dönem kapandı, yeni dönem açıldı — 'Mehmet 2024'te neredeydi?' sorusu hep cevaplanabilir." |

## Yedek örnekler (11 demoda kullanılmıyor; ilgili soru geldiğinde hazır)

| Örnek | Soru | Kullanım |
|---|---|---|
| `SiparisID 1005, Durum = 'IPTAL'` | S11 | İkinci bir pushdown örneği: `WHERE Durum <> N'IPTAL'` kaynağa itilir; iptal satırı ağdan hiç gelmez. |
| `SiparisID 1008, Adet = 3` | S8 | Transformer **loop variable** ile satır çoğaltma: 3 adetlik tek sipariş 3 satıra açılır — flow içinde "for" yok, bu işi loop variable yapar. |
| `usp_UpsertMusteriHedef` | S3, İ2 | Hedef connector'da **Write mode = Call procedure** ile satır-başına upsert. İçindeki `SET NOCOUNT ON` üretim dersidir: olmazsa "yazıldı diyor ama veri yok" tuzağı yaşanır. |

## Beklenen sayılar (hızlı referans)

- Toplam müşteri: **10** · Ankara: **3** · boş şehir: **1** (Burak)
- Toplam sipariş: **12** (1013 canlı eklenince **13**) · eşleşmesiz sipariş: 1013 sonrası **1**
- Demo 2: Filter yolu **10 okunan / 3 dönen** · pushdown yolu **3 okunan**
- Demo 4: Append ikinci koşu **20** → Truncate ile **10**
- Demo 7: koşu öncesi/sonrası hedef **10** (katlanma yok), Ahmet = **Antalya**
- Tarihçe: kurulumda **10 aktif** · SCD koşusundan sonra **12 satır** (Mehmet'in 2 dönemi) · surrogate key başlangıcı: **11**

> **Akış önerisi:** Önce `.sql`'i çalıştırın → doğrulama sorgularıyla mevcut durumu gösterin → demolarda çözümü uygulayın.
> Ortamı baştan almak için script'i komple tekrar çalıştırmak yeterlidir (idempotent).
