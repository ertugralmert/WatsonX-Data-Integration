# 05 · Demo Koşum Rehberi — D1'den D11'e Sıra, Kanıt ve Sıfırlama

> Bu dosya uygulama kılavuzudur: her demo için **hazırlık → koş → kanıt → sıfırlama** tek bakışta.
> Adım adım ekran anlatımı **demo dokümanında** (ilgili bölüm numarası her satırda).
> SQL blokları `03_Demo_Verisi_Kurulumu.sql` içindedir (bölüm 6 = canlı, bölüm 7 = doğrulama, bölüm 8 = sıfırlama).

**Başlamadan:** 04 numaralı dokümandaki "çalıştırma öncesi üç kontrol" tamamlanmış olmalı. Demolar bu sırayla akar; her demo bir öncekinin kavramı üzerine kurulur.

| Demo | Doküman | Ne kanıtlıyor | Hazırlık / canlı SQL | Bakılacak kanıt |
|---|---|---|---|---|
| **D1** İzleme, Paralellik, OSH | §3 | Motor paralel çalışır; kod üretilir | — | Log: `<Peek_1,0>` 5 + `<Peek_1,1>` 5 = 10 · "2 partitions" · Burak `Sehir:NULL` · OSH'ta şifreli parola `{dsnextenc}` |
| **D2** Pushdown | §4 | Filtreyi kaynağa itmek okumayı düşürür | — | Filter yolu: 10 okunan / 3 dönen · Select yolu: **3 okunan** (Ahmet, Zeynep, Kerem) |
| **D3** Lookup + Reject | §5 | Farklı isimli kolonlar join'e engel değil; eşleşmeyen kaybolmaz | 1. koşudan sonra canlı blok: `INSERT ... (1013, 999, ...)` | 1. koşu: 12 eşleşme, reject 0 · 2. koşu: 999 reject'te (Peek_2) |
| **D4** SP, DDL, Yükleme | §6 | Append katlar; Truncate idempotent; SP'ye dummy input gerekmez | Gerekirse `EXEC dbo.usp_HedefiTemizle;` ile temiz başla | 1. koşu hata: `Invalid column name 'MusteriID'` (öğretici hata) · Append 2. koşu: 20 · Truncate: 10 |
| **D5** Custom Mapping, Audit | §7 | Seçici eşleme + sistem makroları | — | Hedefte `Email = NULL`, `YuklemeZamani` ve `KaynakJob` dolu |
| **D6** Window fonksiyonları | §8 | Analitik hesap veritabanına itilir | — | İlk koşu hatası `Incorrect syntax near WHERE` → Sequential ile çözüm · Peek'te `MusteriSira` 1'den başlar |
| **D7** Merge / Upsert | §9 | Değişen güncellenir, yeni eklenir, katlanma olmaz | 1. koşudan sonra: `UPDATE ... Antalya WHERE MusteriID = 1` | Hedef 10 satır kalır; Ahmet = Antalya · Run #1 startup ~1:03 (serverless uyanışı — anlatın) |
| **D8** Parametre + Pipeline | §10 | Koda dokunmadan N farklı koşu; hata dalı | Pipeline mevcut mu? (04 §1.4) | 3 tur Completed (Ankara/İstanbul/İzmir) · hata dalı **Skipped** · Türkçe İ bulgusu: `N'?stanbul'` FAILED |
| **D9** Zamanlama | §11 | Job plana bağlı koşar, merkezi izlenir | Schedule: every 5 minutes (test) | Jobs listesinde **"Started by Scheduler"** · x̄ kıyası (14 sn < 38 sn ort.) · **Demo bitince schedule'ı kapat!** |
| **D10** Platform Connection | §12 | Bağlantı bir kez tanımlanır, her projeden görünür | Katalog yoksa Create catalog (tek seferlik) | Projede "Platform" altında `plat_SQLServer_Egitim` · PostgreSQL 6 varyant + Elasticsearch kartları |
| **D11** SCD Type 2 | §13 | Tarihçe kaybolmadan değişiklik saklanır | SK init job (bir kez, 04 §5) · 1. koşu değişikliksiz · sonra `UPDATE ... Ankara WHERE MusteriID = 3` | 1. koşu: hedefe 0 satır · 2. koşu: Mehmet'in 2 dönemi (kapanan İzmir + açılan Ankara), tablo 12 satır |

## Sıfırlama (bir sonraki seans için)

1. En temizi: `03_Demo_Verisi_Kurulumu.sql`'i **komple tekrar çalıştırın** — ortam demo-başı durumuna döner.
2. Tek tek geri almak isterseniz script bölüm 8'deki bloklar: 1013'ü sil · Ahmet'i Ankara'ya döndür · Mehmet'i İzmir'e döndür + tarihçeyi yeniden yükle (+ SK init job'ını tekrar koş).
3. Demo 9'un test schedule'ını kapatın; Demo 8'in pipeline koşuları için ek işlem gerekmez.

## Sunum notları

- Log okurken **alttan yukarı** okuyun; doğrulamayı satır sırasına değil **stage sayaç toplamlarına** göre yapın.
- Hataları saklamayın — D4'ün "Invalid column name"i ve D6'nın "Incorrect syntax"i bu demoların en öğretici anlarıdır: önce kırın, sonra düzeltin.
- Her sayıyı ekranda SQL ile teyit edin (VS Code yan ekranda açık dursun); böylece her iddia ekranda birlikte doğrulanmış olur.
