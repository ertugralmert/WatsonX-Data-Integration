# Demo Ortamı Teslim Notu

Merhaba,

Bu pakette, eğitimde birlikte gördüğümüz demo ortamının tamamı var: kurulum kılavuzları, SQL script'i, flow export'ları, soru-cevap dosyası ve 11 demoyu ekran ekran anlatan demo dokümanı. Aynı ortamı kendi hesabınızda kurup bütün demoları birebir tekrarlayabilirsiniz. Kuruluma başlamadan önce bu notu bir kez okumanızı rica ederim — özellikle "sizde değişecekler" bölümünü.

## Pakette neler var

| Dosya | Ne işe yarar |
|---|---|
| `00_Indeks.md` | Paketin haritası ve önerilen kurulum sırası |
| `01_Azure_SQL_Kurulumu.md` | Veritabanı tarafını sıfırdan, **ücretsiz** kurma (firewall ve auto-pause tuzaklarıyla) |
| `02_VSCode_MSSQL_Baglanti.md` | SQL istemcisinin (VS Code + MSSQL eklentisi) kurulumu ve kullanımı |
| `03_Demo_Verisi_Kurulumu.sql` | Demo tabloları, tarihçe tablosu, stored procedure'ler + doğrulama ve sıfırlama blokları |
| `03_Demo_Verisi_Aciklama.md` | Hangi "kusurlu" kaydın hangi demoya bağlandığı + beklenen sayılar + anahtar mesajlar |
| `04_watsonx_Projesi_ve_Baglanti.md` | watsonx projesi, SQL Server bağlantısı, **engine IP'sinin firewall'a eklenmesi**, SCD ön hazırlığı |
| `05_Demo_Kosum_Rehberi.md` | D1→D11 uygulama kılavuzu: hazırlık, canlı SQL, kanıt, sıfırlama — tek bakışta |
| `Musteri_Sorulari_Cevaplar.md` | Eğitimde gelen soruların net cevapları, her biri resmi IBM doküman linkiyle |
| Demo dokümanı (PDF, paket kökünde) | 11 demonun ekran görüntülü, gerçek koşu loglu adım adım anlatımı |
| Flow export'ları (zip) | Kanvasta çizdiğimiz akışların dışa aktarılmış hali — import edin, bağlantıyı eşleyin, çizmeye gerek kalmasın |

Önemli bir not: **veri bilerek "kusurlu" hazırlandı** (boş şehir, müşterisi olmayan sipariş gibi). Demolardaki hata senaryoları bu kayıtlara dayanıyor — düzeltmeyin. Script'i çalıştırdıktan sonra sayılarınız şu üçlüyü tutuyorsa ortam doğru kurulmuş demektir: **müşteri 10 · Ankara 3 · sipariş 12**.

## Sizde değişecekler

Ortam iki parçadan oluşuyor: veritabanı (Azure SQL) ve DataStage (IBM watsonx). İkisini de kendi hesaplarınızda açacaksınız; kılavuzlar her ikisini de anlatıyor. Bizim ortamdan farklı olacak yerler:

1. **Sunucu adı.** Kılavuzlarda geçen sunucu adı bizim test ortamımıza ait. Kendi Azure SQL sunucunuzu açtığınızda kendi adınız olacak; SQL script'inde sunucu adı geçmiyor, olduğu gibi çalışır. Veritabanı adını `EGITIM_DS` tutarsanız demo dokümanındaki ekranlarla birebir aynı görüntüyü alırsınız.

2. **Bağlantı bilgileri.** DataStage tarafındaki bağlantıyı (Microsoft SQL Server) kendi sunucu adınız, veritabanınız ve kullanıcınızla oluşturacaksınız. Import ettiğiniz flow'lar ilk açılışta bağlantı sorar; kendi bağlantınızı seçmeniz yeterli.

3. **Güvenlik duvarı (firewall).** İlk bağlantı testi büyük ihtimalle hata verecek — bu normal ve aslında işimize yarıyor: hata mesajının içinde DataStage motorunun IP adresi yazar. O IP'yi Azure SQL'in güvenlik duvarına ekleyince test geçer. Adım adım: 04 numaralı doküman, bölüm 3.

4. **Serverless uykusu.** Azure SQL'in ücretsiz katmanı boşta kalınca uyur; ilk sorgu veya ilk job koşusu 30–60 saniye uzun sürebilir. Hata değildir, ikinci deneme normal hızda geçer. Demo öncesi veritabanına bir `SELECT 1` atıp uyandırmak iyi bir alışkanlık. (Demo dokümanında Demo 7'nin 1:03'lük startup süresi bunun canlı kanıtıdır.)

5. **Pipeline kontrolü.** Döngü ve koşullu akış demosu (Demo 8) Orchestration Pipelines gerektirir. Projenizde New asset ekranında "Pipeline" araması sonuç veriyorsa hazırsınız; vermiyorsa bu demo sizde anlatım düzeyinde kalır, kalan demolar etkilenmez.

6. **SCD demosunda ilk adım.** SCD (tarihçe) demosunu koşmadan önce paketteki küçük "surrogate key init" job'ını bir kez çalıştırmanız gerekiyor — sayaç dosyasını o oluşturur. İkinci koşuda "File exists" derse bu bir hata değil, dosyanın zaten var olduğu anlamına gelir. Detay: 04 numaralı doküman, bölüm 5.

## Önerdiğimiz sıra

1. `01` + `02`: Azure SQL + VS Code (yaklaşık yarım saat)
2. `03`: demo verisi script'i → doğrulama sayılarını kontrol edin
3. `04`: watsonx projesi ve bağlantı — firewall adımı dahil (yaklaşık yarım saat)
4. Flow'ları import edin, bağlantıyı eşleyin
5. `05` rehberi + demo dokümanı ile demoları D1'den D11'e sırayla koşun

Bu sırayı bozmayın; 4. adım bitmeden hiçbir demo çalışmaz.

## Güvenlik notu

Kendi bağlantı şifrelerinizi ve API anahtarlarınızı bu dokümanların içine yazmayın; dokümanlar ekip içinde dolaşacak. Şifreleri kendi şifre yöneticinizde tutmanız yeterli.

Takıldığınız bir adım olursa, takıldığınız ekranın görüntüsüyle birlikte yazın — hangi adımda olduğunuzu söylemeniz çözümü çok hızlandırır.

Başarılar dileriz,
Mert Ertugral — IBM Expert Labs
