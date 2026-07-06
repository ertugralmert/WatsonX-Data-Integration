# WatsonX-Data-Integration

# IBM watsonx DataStage Demo Paketi

Bu repo, IBM watsonx DataStage eğitimleri ve uygulamalı demo çalışmaları için hazırlanmış anonimleştirilmiş örnek varlıkları içerir.

Amaç; DataStage üzerinde temel ETL/ELT geliştirme yaklaşımlarını, veri okuma/yazma adımlarını, dönüşüm mantığını, join/lookup kullanımını, stored procedure çağırma senaryolarını, parametreli job tasarımını, UPSERT mantığını, audit kolonlarını, surrogate key başlangıç akışını ve Slowly Changing Dimension Type 2 yaklaşımını örneklerle göstermektir.

> Bu repo herhangi bir production credential, müşteri verisi veya gerçek ortam secret bilgisi içermez.  
> Flow import sonrasında kullanıcıların kendi database connection bilgisini oluşturması ve flow içindeki bağlantıları kendi ortamlarına göre eşlemesi gerekir.

---

## İçerik

```text
datastage-demo-package/
├── README.md
├── docs/
│   ├── 00_Indeks.md
│   ├── 01_Azure_SQL_Kurulumu.md
│   ├── 02_VSCode_MSSQL_Baglanti.md
│   ├── 03_Demo_Verisi_Aciklama.md
│   ├── 04_watsonx_Projesi_ve_Baglanti.md
│   └── 05_Demo_Kosum_Rehberi.md
├── sql/
│   └── demo_verisi_kurulumu.sql
├── flows/
│   ├── D1_Izleme_Paralellik.zip
│   ├── D2_Pushdown.zip
│   ├── D3_Join_Lookup.zip
│   ├── D4_SP_DDL_Yukleme.zip
│   ├── D5_CustomMap_Audit.zip
│   ├── D6_Windows.zip
│   ├── D7_UPSERT.zip
│   ├── D8_Parametrik.zip
│   ├── D11_SK_Init.zip
│   └── D11_SCD2.zip
└── samples/
    └── connection_template.md
````

---

## Demo Flow Listesi

| Flow                   | Açıklama                                                                    |
| ---------------------- | --------------------------------------------------------------------------- |
| `D1_Izleme_Paralellik` | Temel flow çalıştırma, job izleme ve paralel çalışma davranışının gösterimi |
| `D2_Pushdown`          | Pushdown optimizasyonu ve işlemlerin veritabanı tarafında çalıştırılması    |
| `D3_Join_Lookup`       | Join ve lookup kullanım senaryoları                                         |
| `D4_SP_DDL_Yukleme`    | Stored procedure ve DDL çalıştırma örneği                                   |
| `D5_CustomMap_Audit`   | Custom mapping ve audit kolonlarının oluşturulması                          |
| `D6_Windows`           | Window function kullanım örneği                                             |
| `D7_UPSERT`            | Insert/update mantığı ile hedef tablo güncelleme                            |
| `D8_Parametrik`        | Parametreli job tasarımı                                                    |
| `D11_SK_Init`          | Surrogate key başlangıç değerinin hazırlanması                              |
| `D11_SCD2`             | Slowly Changing Dimension Type 2 örneği                                     |

---

## Ön Gereksinimler

Bu paketi kullanmadan önce aşağıdaki bileşenlere ihtiyaç vardır:

* IBM watsonx DataStage ortamı
* DataStage flow import edilebilen bir proje
* Demo tabloları için bir SQL veritabanı
* watsonx projesi içinde oluşturulmuş bir database connection
* Flow import, compile ve run yetkileri

Bu repodaki SQL scriptleri demo amaçlı hazırlanmıştır. Kendi veritabanı ortamınıza göre uyarlayabilirsiniz.

---

## Kurulum Adımları

### 1. Demo veritabanını oluşturun

`sql/` klasörü altında bulunan SQL scriptini kendi veritabanı ortamınızda çalıştırın.

```text
sql/demo_verisi_kurulumu.sql
```

Bu script, flow’ların kullanacağı demo tablolarını ve örnek verileri oluşturur.

---

### 2. watsonx içinde database connection oluşturun

watsonx projeniz içinde kendi veritabanı bağlantınızı oluşturun.

Demo amaçlı çalışmalarda production credential kullanılmamalıdır.

Örnek connection bilgisi:

```text
Connection name: demo_sql_connection
Database type: SQL Server / Azure SQL / your database
Host: your-server-name
Database: your-database-name
Username: your-username
Password: your-password
```

---

### 3. DataStage flow dosyalarını import edin

`flows/` klasörü altında bulunan flow zip dosyalarını watsonx DataStage projenize import edin.

Import sonrasında her flow’u açıp connection referanslarını kendi oluşturduğunuz connection ile eşleştirin.

---

### 4. Flow’ları compile edin

Her flow’u çalıştırmadan önce compile edin.

Önerilen compile/run sırası:

```text
D1_Izleme_Paralellik
D2_Pushdown
D3_Join_Lookup
D4_SP_DDL_Yukleme
D5_CustomMap_Audit
D6_Windows
D7_UPSERT
D8_Parametrik
D11_SK_Init
D11_SCD2
```

SCD2 demosu için önce `D11_SK_Init`, ardından `D11_SCD2` çalıştırılmalıdır.

---

### 5. Çalıştırın ve sonuçları kontrol edin

Flow’ları çalıştırdıktan sonra hedef tabloları ve job sonuçlarını kontrol edin.

Kontrol edilmesi önerilen noktalar:

* Job çalışma durumu
* Runtime logları
* Okunan/yazılan satır sayıları
* Hedef tablo sonuçları
* Varsa rejected veya unmatched kayıtlar

---

## Önemli Notlar

* Bu flow’lar eğitim ve demo amacıyla hazırlanmıştır.
* Import sonrası connection mapping güncellenmelidir.
* Tablo adları, schema adları ve parametreler ortama göre değiştirilebilir.
* Demo çalışmalarında production veri kullanılmamalıdır.
* Credential, secret, project metadata veya ortam özelindeki hassas bilgiler repoya commit edilmemelidir.

---

## Güvenlik Uyarısı

Bu repo yalnızca anonimleştirilmiş demo varlıkları içermelidir.

Public veya paylaşımlı bir ortama göndermeden önce aşağıdaki bilgilerin repoda bulunmadığından emin olun:

* Password veya API key
* Encrypted password değerleri
* Production server adları
* Müşteri adı veya müşteri verisi
* Kişisel kullanıcı bilgileri
* IBM iç kullanımına özel ekran görüntüleri
* Access control ekran görüntüleri
* Ortam metadata bilgisi içeren full project export dosyaları

Hassas bilgi tespit edilirse ilgili dosya repodan kaldırılmalı ve gerekiyorsa ilgili credential değiştirilmelidir.

---

## Hedef Kitle

Bu demo paketi aşağıdaki kişiler için faydalı olabilir:

* DataStage öğrenmeye başlayanlar
* ETL/ELT geliştiricileri
* Teknik satış ve pre-sales ekipleri
* Müşteri eğitimleri hazırlayan ekipler
* Hands-on DataStage eğitimi yapanlar
* Demo ortamı hazırlayan teknik ekipler

---

## Sorumluluk Reddi

Bu repo resmi bir IBM ürün paketi değildir.

İçerikler öğrenme, demo ve enablement amacıyla hazırlanmış örnek varlıklardır.
Kullanıcılar flow’ları kendi ortamlarına, güvenlik politikalarına ve veritabanı standartlarına göre doğrulamak ve uyarlamakla sorumludur.

---

## Hazırlayan

Mert Ertuğral tarafından IBM watsonx DataStage demo ve eğitim senaryoları için hazırlanmıştır.

Bu repo kişisel bir demo/eğitim çalışmasıdır ve resmi IBM teslim paketi veya ürün çıktısı olarak değerlendirilmemelidir.



