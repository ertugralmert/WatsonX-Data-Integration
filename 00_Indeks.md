# 00 · İndeks — watsonx DataStage Demo Ortamı Paketi

> **Amaç:** Eğitimde gördüğünüz 11 demoyu kendi hesabınızda, sıfırdan ve birebir aynı sayılarla
> tekrarlayabilmeniz. Her dosya tek başına kullanılabilir; PC/hesap değişse bile aynı adımlar geçerlidir.
>
> **Araçlar:** Azure SQL (müşteri dünyası veritabanı) · IBM watsonx DataStage (entegrasyon) ·
> VS Code + MSSQL eklentisi (SQL istemcisi — Azure Data Studio 28 Şub 2026'da emekliye ayrıldığı için).

---

## Kurulum sırası

| Sıra | Dosya | İçerik | Süre |
|---|---|---|---|
| 0 | **Teslim_Notu_Once_Okuyunuz.md** | Paket haritası + "sizde değişecekler" | 5 dk |
| 1 | **01_Azure_SQL_Kurulumu.md** | Azure SQL'i sıfırdan ücretsiz kurma, firewall, auto-pause tuzağı | ~20 dk |
| 2 | **02_VSCode_MSSQL_Baglanti.md** | VS Code + MSSQL eklentisi: kurulum, bağlanma, sorgu, Object Explorer | ~10 dk |
| 3 | **03_Demo_Verisi_Kurulumu.sql** | Demo tabloları + bilerek "kusurlu" satırlar + tarihçe + SP'ler (idempotent) | ~5 dk |
| 3b | **03_Demo_Verisi_Aciklama.md** | Hangi kusur hangi demoya bağlı + beklenen sayılar + anahtar mesajlar | okuma |
| 4 | **04_watsonx_Projesi_ve_Baglanti.md** | watsonx projesi, SQL bağlantısı, **engine IP → firewall**, SCD ön hazırlığı | ~30 dk |
| 5 | **05_Demo_Kosum_Rehberi.md** | D1→D11: hazırlık / canlı SQL / kanıt / sıfırlama — tek sayfa | uygulama sırasında açık |

**Referanslar (kurulum gerektirmez):**

- **Demo dokümanı (PDF, paket kökünde)** — 11 demonun ekran görüntülü, gerçek koşu loglu anlatımı; 05'teki her satır bu dokümanın ilgili bölümüne işaret eder.
- **Musteri_Sorulari_Cevaplar.md** — soru bazlı hızlı cevaplar, her başlıkta resmi IBM linki.
- **Flow export'ları (zip)** — import edin, bağlantıyı eşleyin; sıfırdan çizmek isteyenler için demo dokümanı zaten her adımı anlatıyor.

---

## Demo → doküman → veri haritası

| Demo | Konu | Doküman | Veri dayanağı |
|---|---|---|---|
| D1 | İzleme, paralellik, OSH | §3 | 10 müşteri; Burak'ın boş şehri |
| D2 | Filter vs pushdown | §4 | Ankara = 3 |
| D3 | Lookup + reject | §5 | `Musteri_No` ≠ `MusteriID`; canlı 999 siparişi |
| D4 | SP, DDL, Append/Truncate | §6 | `MusteriHedef.MusteriNo`; `usp_HedefiTemizle` |
| D5 | Custom mapping, audit | §7 | `Email` (bilerek boş), `YuklemeZamani`, `KaynakJob` |
| D6 | Window fonksiyonları | §8 | Sipariş tutarları (ROW_NUMBER senaryosu) |
| D7 | Merge / upsert | §9 | Canlı: Ahmet → Antalya |
| D8 | Parametre + pipeline döngüsü | §10 | Şehir listesi; Türkçe İ bulgusu |
| D9 | Zamanlama, izleme | §11 | D2 flow'u (veri değişmez) |
| D10 | Platform connection | §12 | Bağlantı bilgileri (veri değişmez) |
| D11 | SCD Type 2 | §13 | `Musteriler_Tarihce`; canlı: Mehmet Kaya → Ankara |

---

## Çalıştırma öncesi üç kontrol

1. **DB uyandır:** VS Code'da `SELECT 1;` → auto-pause'dan uyandır, oturumu açık tut.
2. **Firewall:** kendi IP'niz + engine IP'si ekli mi? "client IP not allowed" görürseniz IP'nizi yenileyin.
3. **Veri hazır mı:** script çalıştı mı, sayılar tutuyor mu? (**müşteri 10 · Ankara 3 · sipariş 12 · tarihçe 10 aktif**)
