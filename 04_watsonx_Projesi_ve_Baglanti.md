# 04 · watsonx Projesi ve DataStage → Azure SQL Bağlantısı

> **Bu dosya neyi çözüyor?** Veritabanı tarafı hazır (dosya 01–03); şimdi IBM tarafını kuruyoruz:
> watsonx projesi, SQL Server bağlantısı ve iki tarafı buluşturan **firewall** adımı.
> Ekran görüntülü anlatım demo dokümanının 2. bölümündedir ("Ortam Kurulumu"); burada
> sırayı, sizde farklı olacak değerleri ve bilinen tuzakları topluca veriyorum.

---

## 1. Hesap ve proje

1. `https://dataplatform.cloud.ibm.com` → IBM Cloud hesabınızla giriş yapın. Bölge olarak
   DataStage'in bulunduğu bölgeyi seçin (bizim ortamda **Toronto / ca-tor**; sizde hangi bölgede
   provision edildiyse o).
2. Ana ekrandan **Create a project** → ad: `DataStage-Demo` (siz farklı verebilirsiniz) →
   depolama olarak hesabınızdaki **Cloud Object Storage** örneğini seçin → **Create**.
3. Kontrol: proje → **Assets → New asset** ekranında `datastage` arattığınızda
   **Transform and integrate data** kartı görünmeli. Görünmüyorsa hesabınızda DataStage
   servisi henüz yok demektir; IBM Cloud kataloğundan DataStage servisini oluşturup projeyle
   ilişkilendirin.
4. **Pipeline kontrolü:** aynı ekranda `pipeline` aratın. Sonuç çıkıyorsa döngü/koşul demoları
   (Demo 8) sizde canlı koşar; çıkmıyorsa o demo anlatım düzeyinde kalır, kalanlar etkilenmez.

## 2. SQL Server bağlantısı

**New asset → Connect to a data source → Microsoft SQL Server.** Dosya 01'de kaydettiğiniz
bilgilerle doldurun:

| Alan | Değer (sizin ortamınızdan) |
|---|---|
| Name | `conn_SQLServer_Egitim` (öneri; serbest) |
| Server / Host | `<sunucu-adiniz>.database.windows.net` |
| Port | `1433` |
| Database | `EGITIM_DS` |
| Username / Password | `ds_admin` / *(sizin parolanız)* |
| Certificates | **Port is SSL-enabled** işaretli (Azure SQL SSL zorunlu tutar) |

**Test connection** deyin — ve ilk testin **hata vermesi normaldir**, iki bilinen sebebi var:

## 3. İlk test neden hata verir? (iki bilinen durum)

**a) Firewall — "Cannot open server ... Client with IP address 'x.x.x.x' is not allowed":**
Bu hata aslında işimize yarar: mesajın içindeki IP, **DataStage motorunun çıkış IP'sidir.**
O IP'yi Azure tarafında sunucunun güvenlik duvarına ekleyin:

1. Azure portal → SQL **server** kaydınız (veritabanı değil, sunucu) →
   **Security → Networking → Firewall rules → Add a firewall rule**
2. Rule name: `datastage-engine` · Start IP = End IP = hatadaki IP → **Save**
3. watsonx'e dönüp testi tekrarlayın.

> Not: "Allow Azure services…" ayarı yalnız **Azure içi** kaynakları kapsar; IBM Cloud Azure'ın
> içi olmadığı için DataStage'i içeri almaz — engine IP'sini ayrıca eklemek şarttır.
> Motor farklı bir IP'den çıkarsa (nadir) aynı adımı yeni IP için tekrarlarsınız.

**b) Serverless uykusu — "timeout":** Azure SQL'in ücretsiz katmanı boşta uyur; ilk deneme
veritabanını uyandırırken zaman aşımına düşebilir. 30–60 saniye bekleyip tekrar deneyin —
ikincisi geçer. Demo öncesi VS Code'dan `SELECT 1;` atmak bu gecikmeyi tamamen ortadan kaldırır.

Test **successful** olunca **Create** ile bağlantıyı kaydedin. (İsterseniz aynı bağlantıyı
Data → Connectivity altında **platform bağlantısı** olarak da kurabilirsiniz — tüm projelerden
görünür; demo dokümanı Demo 10 bunu anlatıyor.)

## 4. Flow'ları import etme (sıfırdan çizmek istemeyenler için)

1. Proje → Assets → **Import assets** → paketteki flow export zip'ini seçin.
2. Import sırasında/sonrasında flow'lar bağlantı sorar: kendi `conn_SQLServer_Egitim`
   bağlantınızı eşleyin. Başka değişiklik gerekmez — tablolar dosya 03'teki script'le birebir.
3. Her flow'u ilk açışta bir kez **Compile** edin; "Last compiled" rozeti güncellenir.
   (Flow adındaki DRAFT/COMPLETED gibi ibareler bizim koyduğumuz etiketlerdir, sistem durumu
   değildir — gerçek durum rozettedir.)

## 5. Demo 11 (SCD) için tek seferlik hazırlık: surrogate key dosyası

SCD stage, yeni anahtar üretmek için engine üzerinde bir **state dosyası** kullanır
(`/tmp/scd_tarihce_sk.txt`, başlangıç değeri **11**) ama bu dosyayı **kendisi yaratmaz**.
Paketteki **Surrogate Key Generator init job'ını** (Key source action = Create, aynı dosya
adı) SCD demosundan önce **bir kez** koşun.

- İkinci kez koşarsa **"File exists"** hatası verir — bu bir arıza değil, sayacın yanlışlıkla
  sıfırlanmasını önleyen korumadır. Dosya zaten var demektir, devam edin.
- Tarihçe tablosunu sıfırlarsanız (script bölüm 8) init job'ını da yeniden koşmanız gerekir
  ki sayaç ile tablo aynı noktadan başlasın.

## 6. Çalıştırma öncesi üç kontrol

1. **DB uyandır:** VS Code'da `SELECT 1;` → oturumu açık tut.
2. **Firewall:** kendi IP'niz + engine IP'si ekli mi? IP değiştiyse ("client IP not allowed")
   portal/VS Code yeni IP'nizi eklemeyi önerir — kabul edin.
3. **Veri hazır mı:** `03_Demo_Verisi_Kurulumu.sql` çalıştı mı, doğrulama sayıları tutuyor mu
   (müşteri = 10, Ankara = 3, sipariş = 12, tarihçe = 10 aktif)?

> Bir de zamanlama notu: Demo 9'da kurduğunuz test schedule'ını ("every 5 minutes") demo
> bitince **kapatın** — 5 dakikada bir koşan job serverless veritabanını sürekli uyandırıp
> ücretsiz kotayı tüketir.
