# 01 · Azure SQL Ortam Kurulumu — Sıfırdan, Ücretsiz

> **Bu dosya neyi çözüyor?** Demoların "müşteri dünyası" SQL Server'ını sıfırdan, **ücretsiz** kuruyoruz.
> DataStage'in bağlanacağı veritabanı bu olacak; bütün demolar (pushdown, upsert, SCD…) buraya çalışacak.
>
> **Önemli mimari karar — neden yerel SQL Server değil de Azure SQL?**
> DataStage motoru IBM Cloud'da çalışıyor; sizin makinenizdeki *yerel* bir SQL Server'a internet
> üzerinden ulaşamaz (NAT/firewall arkasında). Azure SQL ise bulutta, bir firewall kuralıyla dışarıdan
> erişilebilir. Bu yüzden ortam **Azure SQL** olmalı.

---

## 0. Önkoşullar (5 dakika)

- Bir **Azure hesabı**. Yoksa `https://azure.microsoft.com/free` → ücretsiz hesap. (SQL'in ücretsiz
  teklifi her abonelikle çalışır; ayrı bir "free account" şart değil ama kredi de verir.)
- Bir tarayıcı (Edge/Chrome). Azure portal tamamen web tabanlı; makinenize bir şey kurmanıza gerek yok.
- Parola yöneticisi — birazdan **sunucu adı, kullanıcı, parola**yı kaydedeceğiz.

---

## 1. Ücretsiz Azure SQL Database oluşturun

Azure'ın **ücretsiz teklifi**: abonelik başına **10 adede kadar** General Purpose veritabanı; her biri için
aylık **100.000 vCore-saniye işlem + 32 GB veri + 32 GB yedek**. Süre sınırı yok, her ay sıfırlanır —
demo için fazlasıyla yeter.

**Adımlar:**

1. Tarayıcıda **`https://aka.ms/azuresqlhub`** adresine gidin (Azure SQL hub'ı).
2. **Create a database** kutusunda **`Start free`** butonuna tıklayın.
   - **Create SQL Database** sayfasında üstte **"Free offer applied!"** bandını görmelisiniz.
   - Sağdaki **Cost summary / Estimated Cost** kartı **$0** gösteriyorsa doğru yoldasınız.
   - *Banner çıkmazsa:* Advanced configuration'da **logical server**'ı dropdown'dan tekrar seçin; teklif geri gelir.

3. **Basics** sekmesini doldurun:
   - **Subscription:** mevcut aboneliğiniz (otomatik seçili).
   - **Resource group:** `Create new` → ad: **`rg-egitim`** → OK. (Her şeyi tek grupta toplamak,
     iş bitince tek tıkla silmeyi kolaylaştırır.)
   - **Database name:** **`EGITIM_DS`** — bu adı korursanız demo dokümanındaki ekranlarla birebir
     aynı görüntüyü alırsınız.
   - **Server (logical server):** `Create new`
     - **Server name:** **küresel olarak benzersiz** olmalı (Azure anında "müsait mi" der).
       Örn. `firmaniz-egitim-srv` (kendi adınızı/sayınızı ekleyin).
     - **Location (region):** size veya DataStage'e yakın bir bölge. Motor **Kanada-Toronto**'daysa
       **`Canada Central`** iyi eşleşir; demo için herhangi bir bölge de çalışır.
     - **Authentication method:** **`Use SQL authentication`** (en basiti; DataStage connector'ı da bunu sever).
     - **Server admin login:** **`ds_admin`** (kişisel bilgi yazmayın).
     - **Password / Confirm password:** güçlü bir parola (büyük+küçük+rakam+sembol). **KAYDEDİN.**
     - **OK**.
   - **Want to use SQL elastic pool?** → **No**.
   - **Workload environment:** **Development** (ücretsiz/serverless ayarlarını otomatik getirir).

4. **Compute + storage:** ücretsiz teklifte zaten **General Purpose – Serverless** gelir, dokunmayın.
   - **"Behavior when free offer limit reached"** → **`Auto-pause the database until next month`** bırakın
     (ücretsiz kalmanın garantisi; limit dolarsa ay sonuna kadar duraklatır, fatura gelmez).
   - ⚠️ **Demo tuzağı:** serverless veritabanı boştayken **otomatik duraklar (auto-pause)**. İlk bağlantı
     veritabanını "uyandırırken" 30–60 sn sürebilir, hatta ilk denemede zaman aşımına düşebilir.
     **Çözüm:** demodan hemen önce bir `SELECT 1` çalıştırıp DB'yi uyandırın ve oturumu açık tutun (bkz. Bölüm 5).

5. **Networking** sekmesi (KRİTİK):
   - **Connectivity method:** **`Public endpoint`**.
   - **Firewall rules:**
     - **`Allow Azure services and resources to access this server`** → **Yes**.
     - **`Add current client IP address`** → **Yes** (makinenizin şu anki IP'sini ekler; VS Code buradan bağlanacak).
   - ⚠️ **DataStage için not:** "Allow Azure services" yalnızca **Azure içi** kaynakları açar. IBM Cloud
     Azure'ın *içi değildir*; DataStage motorunu bu ayar **kapsamaz**. Motorun çıkış IP'sini ayrı bir
     firewall kuralı olarak ekleyeceğiz — adımı 04 numaralı dokümanda, bağlantı testinde yapacağız
     (hata mesajı IP'yi kendisi söylüyor).

6. Diğer sekmeleri (Security / Additional settings / Tags) varsayılan bırakın.
   - *(Additional settings'te örnek AdventureWorksLT yüklenebilir; ama biz kendi demo tablolarımızı
     dosya 03 ile kuracağız, gerek yok.)*

7. **Review + create** → **Create**. Dağıtım ~2–5 dk sürer.

---

## 2. Bağlantı bilgilerini toplayın (dosya 02 ve 04'te kullanılacak)

Dağıtım bitince **Go to resource** → veritabanının **Overview** sayfası. Şunları kaydedin:

| Alan | Nerede | Örnek değer |
|---|---|---|
| **Server name (tam ad)** | Overview → *Server name* | `firmaniz-egitim-srv.database.windows.net` |
| **Database name** | — | `EGITIM_DS` |
| **Port** | (sabit) | `1433` |
| **Admin login** | (siz girdiniz) | `ds_admin` |
| **Password** | (siz girdiniz) | *(gizli — şifre yöneticinizde)* |

DataStage SQL Server connector'ı da tam bu beşliyi ister: host / port / database / kullanıcı / parola (+ SSL).

---

## 3. Hızlı doğrulama (portal içinden, araçsız)

Henüz VS Code kurmadan bağlantıyı test edebilirsiniz:

1. Veritabanı sayfasında sol menü → **Query editor (preview)**.
2. `ds_admin` + parolayla giriş yapın.
3. Şunu çalıştırın:
   ```sql
   SELECT @@VERSION AS surum, DB_NAME() AS veritabani;
   ```
   Sürüm ve `EGITIM_DS` dönerse ortam ayakta. ✅

> İlk girişte "client IP not allowed" derse: portal size **kendi IP'nizi firewall'a ekleme** bağlantısı
> sunar; tıklayın, ekleyin, tekrar deneyin.

---

## 4. Firewall — üç ayrı kapı, karıştırmayın

Demoda en çok kafa karıştıran yer burası. Net olalım:

- **`Allow Azure services` (Yes):** yalnız **Azure'ın kendi içindeki** kaynaklara izin verir.
  IBM Cloud Azure değil → bu ayar tek başına DataStage'i **içeri almaz**.
- **Sizin client IP'niz (eklendi):** VS Code'un kendi makinenizden bağlanmasını sağlar. ✅
- **DataStage motorunun çıkış IP'si:** bağlantı testinin ilk hatasındaki mesajda yazar; onu
  **Add a firewall rule** ile sunucuya eklersiniz. Adım adım: 04 numaralı doküman, bölüm 3.

> ⚠️ **Client IP'niz değişir:** ev/ofis/VPN değişince IP değişir ve bağlantı "client IP not allowed"
> verir. O an VS Code/portal yeni IP'nizi eklemeyi teklif eder — kabul edin, devam edin. Bu bir hata
> değil, beklenen davranıştır.
>
> **Güvenlik notu:** 0.0.0.0–255.255.255.255 aralığını açma kestirmesinden kaçının — sunucuyu
> tüm internete açar. Motor IP'sini eklemek 30 saniyelik iştir.

---

## 5. Maliyeti $0 tutmak + demo öncesi "uyandırma" ritüeli

- **Auto-pause açık** olduğu sürece ay sonuna kadar **$0**. Kullanımı izlemek için: veritabanı →
  Overview → **"Free amount remaining"** metriği.
- **Demo öncesi ritüel (hızlı kontrol listesi):**
  1. Demodan ~5 dk önce VS Code'dan (veya Query editor'dan) `SELECT 1;` çalıştırın → DB uyanır.
  2. Oturumu/sorgu sekmesini **açık tutun** ki demo boyunca tekrar duraklamasın.
  3. *(İsterseniz demo penceresinde auto-pause'u geçici kapatabilirsiniz: veritabanı → Compute + storage.
     Ücretsiz vCore-saniye limitini aşarsanız ücret başlar; demo bitince geri açın.)*
- **Zamanlama uyarısı:** Demo 9'da kuracağınız "every 5 minutes" test schedule'ını demo bitince kapatın —
  yoksa job veritabanını sürekli uyandırıp ücretsiz kotayı yer.
- **İşiniz bitince temizlik:** `rg-egitim` kaynak grubunu silerseniz her şey (DB + sunucu) tek hamlede gider.

---

## 6. Demolarla bağlantı

Bu ortam, demo dokümanındaki "müşteri dünyası" SQL Server'ının birebir karşılığıdır:

- **Demo 2** pushdown: `Sehir = N'Ankara'` WHERE'ini kaynağa itme (3 satır).
- **Demo 3** farklı isimli kolonlar: `Siparisler.Musteri_No` vs `Musteriler.MusteriID` (bilerek farklı — dosya 03).
- **Demo 4** yükleme desenleri: hedef `dbo.MusteriHedef`, `usp_HedefiTemizle` (dosya 03).
- **Demo 7** upsert ve **Demo 11** SCD: canlı UPDATE blokları (dosya 03, bölüm 6).

> **Sonraki adım:** `02_VSCode_MSSQL_Baglanti.md` — bu veritabanına bağlanacağınız SQL istemcisi.
