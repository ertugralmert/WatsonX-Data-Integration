# 02 · VS Code + MSSQL Eklentisi — Kurulum, Bağlanma, Kullanım

> **Bu dosya neyi çözüyor?** Azure SQL'e bağlanacağınız "kontrol odası"nı kuruyoruz.
> **Neden VS Code + MSSQL eklentisi?** Microsoft, **Azure Data Studio'yu 28 Şubat 2026'da emekliye
> ayırdı** (artık güncelleme/güvenlik yaması yok) ve herkesi **MSSQL eklentili VS Code**'a yönlendiriyor.
> Ücretsiz, taşınabilir, Windows/Mac/Linux'ta aynı. (Tam yönetim/SQL Agent gerekirse SSMS bir alternatif;
> demo için VS Code fazlasıyla yeterli.)

---

## 1. VS Code'u kurun (yoksa)

- **En hızlısı (Windows / PowerShell):**
  ```powershell
  winget install -e --id Microsoft.VisualStudioCode
  ```
- **Veya:** `https://code.visualstudio.com` → **Download** → kurun.

---

## 2. MSSQL (SQL Server) eklentisini kurun

1. VS Code'u açın.
2. Sol **Activity Bar**'da **Extensions** simgesi (veya **Ctrl+Shift+X**).
3. Arama kutusuna **`mssql`** yazın.
4. Sonuçlarda **"SQL Server (mssql)"** — yayıncı **Microsoft** — **Install**.
5. Kurulunca sol Activity Bar'da yeni bir **sunucu (veritabanı) simgesi** belirir. Bu, **SQL Server** panelidir.

---

## 3. Azure SQL'e bağlanın

1. Activity Bar → **SQL Server** simgesi → panelde **"Add Connection"** satırı.
2. Açılan **Connection dialog**'da üç giriş yolu var; en netini kullanın:

   **Yol A — Parameters (önerilen, elle):**
   | Alan | Değer |
   |---|---|
   | **Server name** | `firmaniz-egitim-srv.database.windows.net` *(dosya 01'de kaydettiğiniz)* |
   | **Authentication type** | `SQL Login` |
   | **User name** | `ds_admin` |
   | **Password** | *(parolanız)* |
   | **Save Password** | `Yes` (her seferinde sormasın) |
   | **Database** | `EGITIM_DS` |
   | **Trust server certificate** | **işaretsiz bırakın** (Azure SQL'in sertifikası geçerlidir) |
   | **Connection group / Profile name** | varsayılan/boş bırakılabilir |
   - **Connect**.

   **Yol B — Browse Azure:** Azure'a giriş yapın → Subscription → Resource group → Server → Database seçin.
   Bilgileri elle yazmadan bağlanırsınız.

   **Yol C — Connection String:** hazır bir bağlantı dizeniz varsa doğrudan yapıştırın.

3. **Firewall otomatik istemi:** makineniz daha önce eklenmediyse VS Code "Azure firewall'a IP'nizi
   ekleyeyim mi?" diye sorabilir → Azure'a giriş yapın → **Add my client IP** → tekrar bağlanın.
   (Bu, dosya 01'deki firewall kuralının VS Code'dan yapılan kısa yolu.)

4. Bağlanınca panelde **Connections** altında sunucunuz + `EGITIM_DS` görünür. ✅

> **Sertifika hatası gelirse** ("certificate chain… not trusted"): bağlantı ayarında **Trust server
> certificate**'i işaretleyip tekrar deneyin. Azure SQL'de normalde gerekmez; yerel/özel sunucularda gerekebilir.

---

## 4. Sorgu çalıştırma (günlük akış)

1. `EGITIM_DS` üzerine **sağ tık → New Query** (veya yeni bir `.sql` dosyası açıp sağ alttan dil modunu
   **SQL** yapın ve bağlantıyı seçin).
2. Sorguyu yazın, çalıştırın: **▶ (Execute)** butonu veya **Ctrl+Shift+E**.
3. Sonuçlar alt panelde **grid** olarak gelir; sağ tıkla **JSON/CSV/Excel**'e aktarabilirsiniz.

**Hızlı test:**
```sql
SELECT TOP 5 name, type_desc FROM sys.objects ORDER BY name;
```

---

## 5. Object Explorer (nesne ağacı)

- **SQL Server** paneli → sunucu → `EGITIM_DS` → **Tables / Views / Programmability (Stored Procedures)**.
- Bir tabloya sağ tık → **Select Top 1000** ile içeriği hızlı görün.
- Demoda işinize yarayacak: DataStage job'ı koştuktan sonra `dbo.MusteriHedef`'e sağ tık → veriyi görün →
  satırların geldiğini **canlı** kanıtlayın.

---

## 6. Demo için pratik ipuçları

- **DB uyandırma:** auto-pause yüzünden ilk sorgu yavaş kalabilir; `SELECT 1;` çalıştırın, birkaç
  saniyede uyanır (bkz. dosya 01, Bölüm 5).
- **Bağlantı profili kaydı:** bir kez kaydedince **Recent/Saved Connections**'tan tek tıkla dönersiniz —
  sunum sırasında zaman kazandırır.
- **Çoklu sekme:** bir sekmede `03_Demo_Verisi_Kurulumu.sql` (canlı bloklar), diğerinde doğrulama
  sorguları dursun; demolar sırasında aralarında hızlı geçersiniz.
- **Taşınabilirlik:** bağlantı profilleriniz VS Code ayarlarında. Yeni bir makineye geçerseniz eklentiyi
  kurup profili yeniden eklemek 2 dakika.

---

## 7. Demolarla bağlantı

VS Code, demolar boyunca **doğrulama ve canlı müdahale** aracınız:

- **Demo 3:** reject senaryosu için 999'lu siparişi buradan eklersiniz (script bölüm 6).
- **Demo 4:** Append katlanmasını (`COUNT = 20`) ve Truncate düzeltmesini (`COUNT = 10`) burada sayarsınız.
- **Demo 7:** Ahmet'i Antalya'ya buradan taşır, koşu sonrası hedefi burada doğrularsınız.
- **Demo 11:** Mehmet Kaya'nın iki dönemini (`WHERE MusteriID = 3`) burada gösterirsiniz.

> **Sonraki adım:** `03_Demo_Verisi_Kurulumu.sql` — bu bağlantı üzerinden çalıştıracağınız demo verisi.
