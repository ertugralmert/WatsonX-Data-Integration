# Sık Sorulan Sorular — Net Cevaplar ve Resmi Kaynaklar

Bu dosya, eğitim ve demolar sırasında gelen soruların derli toplu cevabıdır. Her başlık bir soru; altında kısa cevap ve konunun resmi IBM dokümanı var. Ürün sürümle geliştiği için menü adları zaman içinde değişebilir; bir link açılmazsa şu iki ana sayfadan başlığı aratmak yeterli:

- watsonx.data integration ana dokümanı: https://www.ibm.com/docs/en/watsonx/wdi/saas
- DataStage konu ağacı: https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage.html

Not: Orchestration Pipelines bazı bölge ve planlarda bulunmayabilir. Projenizde New asset ekranında "Pipeline" çıkıyor mu diye bakın; çıkmıyorsa döngü ve koşullu akışla ilgili başlıklar sizde anlatım düzeyinde kalır.

---

## Job'ları zamanlayabilir miyiz?

Evet. Job oluştururken (veya sonradan Edit job ile) Schedule to run açılır; başlangıç tarihi-saati ve tekrar sıklığı (dakika, saat, gün, hafta) seçilir. Hafta sonlarını hariç tutma ve planın bitiş tarihi gibi ayarlar da aynı ekranda. Birden fazla job'ı bağımlılıkla veya döngüyle koşturmak gerekiyorsa job yerine Pipeline zamanlanır. Kurumsal otomasyonda cpdctl/REST de kullanılabilir. Zamanlayıcının başlattığı koşular logda "Started by Scheduler" imzasıyla görünür.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage-run-job.html

## Alt çizgili veya özel karakterli kolon adları neden okunmuyor?

Alt çizgi aslında geçerli bir karakterdir; sorun genelde boşluk, Türkçe karakter veya tırnaklama eksikliğidir. Connector'da "Enable quoted identifiers" açılır, ya da Read method Select yapılıp SELECT içinde alias verilir. Akışın gerisi temiz adla çalışır.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage-connectors.html

## Tireli (-) kolon veya tablo adlarıyla çalışabilir miyiz?

Tire SQL'de çıkarma operatörü olduğu için tireli adın tırnaklanması şart: SQL Server'da [musteri-adi] yazımı ya da connector'da quoted identifiers. En pratik yol Select modunda alias vermek: `SELECT [musteri-adi] AS musteri_adi ...` — sonrası standart akış. Bir üstteki başlıkla aynı aile; mesele karakterin kendisi değil, tırnaklama.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage-connectors.html

## Stored procedure çağırmak için sahte bir input akışı kurmak gerekiyor mu?

Hayır. Girdisiz, çalış-bitir prosedürler connector'ın Before/After SQL alanından EXEC ile çağrılır. Parametreli, satır başına çalışacak prosedürler için ayrı bir Stored Procedure stage var. Üretimde prosedürün başına SET NOCOUNT ON koymak sayaç karışıklığını önler.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage-supported-conn.html

## DDL (CREATE, DROP, TRUNCATE) çalıştırabilir miyiz?

Evet, iki yolla: connector'ın Before/After SQL alanına doğrudan DDL yazılır, ya da hedefte Table action = Create/Replace seçilir ve DDL'i motor üretir.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage-connectors.html

## Peek stage üretimde kalır mı? Copy ile farkı ne? Log'daki ,0 ,1 ne demek?

Peek bir geliştirme aracıdır; işi bitince kaldırılmalı, yoksa logu şişirir. Copy ise derleme sırasında zaten optimize edilip kaldırılır, maliyeti yoktur. Log satırlarındaki ,0 ve ,1 ekleri paralel partition numaralarıdır — motor veriyi kanallara bölüp aynı anda işler. İşin planını görmek için score, üretilen kodu görmek için View OSH kullanılır.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/ds_metrics.html

## Çıktı dosya adını veya bir değeri çalıştırma anında verebilir miyiz?

Evet. Job parametresi veya Parameter set tanımlanır; özellik içinde `#parametre#` yazımıyla kullanılır (örnek: cikti_#pTarih#.csv). Run anında değer sorulur ya da kayıtlı değerle koşar. Önemli bir ayrıntı: parametre değeri veriyle birebir eşleşmeli. Eşleşmezse job hata vermez, sıfır satırla başarıyla biter — o yüzden sadece statüye değil satır sayacına da bakmak gerekir.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/create-and-use-parameter-sets.html

## Join neden iki tarafta aynı isimli kolon istiyor?

Paralel mimaride join anahtarı iki tarafta aynı ada gelip aynı partition'da buluşmak zorunda. Kolon adları farklıysa üç seçenek var: kaynak SELECT'inde alias vermek (en temizi), Transformer'da rename etmek, ya da Lookup stage kullanmak — Lookup'ın key expression alanı farklı isimli kolonları doğrudan eşler, alias'a bile gerek kalmaz. Lookup'a bir de reject linki eklenirse eşleşmeyen kayıtlar sessizce kaybolmaz, ayrı bir kuyruğa düşer.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage.html (Join ve Lookup stage konuları)

## Join ayarını kaydediyorum ama geri dönüyor, neden?

Eksik anahtar eşlemesi geçersiz bir konfigürasyondur; ekran kaydetmez ya da derlemede yakalanır. Anahtar eşlemesi Output sekmesinde eksiksiz tanımlanıp derlenince kalıcı olur.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage-run-job.html

## Flow içinde döngü (loop) kurabilir miyiz?

Flow'un kendi içinde klasik bir for döngüsü yok; tekrar eden işin adresi Orchestration Pipeline. Loop in sequence (veya parallel) düğümü bir liste, metin ya da sayı aralığı üzerinde döner; çalıştırılacak job döngünün içine konur ve job'ın parametresi döngünün Item çıktısına bağlanır ("Select from another node"). Böylece liste büyüdükçe tur sayısı artar ama job'a dokunulmaz. Tarih bazlı geriye doldurma (backfill) için Range tipi ve Counter çıktısı kullanılır. Satır çoğaltma gibi akış-içi ihtiyaçlar içinse Transformer'ın loop variable özelliği var.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/orchestrating-flows.html

## Excel'den SQL Server'a veri aktarabilir miyiz?

Evet: Excel stage (sayfa adı + ilk satır başlık ayarı) → istenirse Transformer → SQL Server connector. Dikkat edilecek nokta tekrar koşular: Append modu hafızasızdır, her koşuda üstüne ekler ve veri katlanır. Tam yükleme deseni için Table action = Truncate seçilir; job kaç kez koşarsa koşsun sonuç aynı kalır.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage-connectors.html

## Neden önce tüm veri çekilip sonra filtreleniyor? Filtreyi kaynağa itebilir miyiz?

Filter stage akış içinde çalışır — veri önce ağdan gelir, sonra elenir. Kalıcı çözüm pushdown: Read method Select yapılır ve WHERE koşulu SQL'in içine yazılır; elemeyi veritabanı yapar, ağdan yalnızca gereken satırlar geçer. Pratik kural: tek koşullu eleme kaynağa itilir; Filter stage, veriyi birden çok yola ayırmak gerektiğinde kullanılır.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/sql_pushdown.html

## ROW_NUMBER, RANK gibi analitik fonksiyonları kullanabilir miyiz?

Evet, en performanslı yol pencere fonksiyonunu SQL'e yazıp veritabanına hesaplatmak: Select modunda `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...)` ve ailesi. Bir uyarı: özel SQL yazılan kaynakta Execution mode Sequential yapılmalı — Parallel modda motor sorguya kendi bölme koşulunu enjekte eder ve pencere fonksiyonlu sorguda sözdizimi bozulabilir. Aynı hesap istenirse Transformer stage variable ile motor tarafında da yapılır ama veritabanı bu işe daha uygundur.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/sql_pushdown.html

## Veri kalitesi kuralları nasıl çalışıyor?

Akış şöyle: kural tanımı yazılır, kural üretilir, ilgili kolona bağlanır, çalıştırılır; sonuçta bir kalite skoru ve kuralı ihlal eden satırların listesi gelir. Doluluk, tekillik, format ve veri sınıfı gibi boyutlar ölçülür.
https://dataplatform.cloud.ibm.com/docs/content/wsj/quality/data-quality.html

## Bir bağlantıyı bütün projelerden görünür yapabilir miyiz?

Evet. Ana menüden Data → Platform connections altında oluşturulan bağlantı, Platform assets catalog'da yaşar ve tüm projelerden erişilir; proje içindeki bağlantı listesinde "Platform" başlığı altında çıkar. Katalog hesapta bir kez oluşturulur (admin işi) ve Access control sekmesinde Admin/Editor/Viewer rolleriyle kimin ne yapabileceği yönetilir — herkes görür demek herkes değiştirir demek değildir. Parametreler için durum farklı: parametre setleri proje varlığıdır, başka projeye export/import ile taşınır.
https://dataplatform.cloud.ibm.com/docs/content/wsj/manage-data/platform-conn.html

## Job'ı çalışırken nasıl izleriz? Üretilen kodu görebilir miyiz?

Dört pencere var: Run details canlı satır sayıları ve hızı gösterir; View log tüm mesajları; View OSH derlemenin ürettiği kodu; score ise işin planını (kaç partition, nerede sort/buffer var). Log okumanın pratik yolu: en alttan yukarı okumak ve doğrulamayı satır sırasına değil stage sayaçlarının toplamına göre yapmak.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/ds_metrics.html

## Paralelliği nasıl kontrol ederiz?

Paralellik derecesini config'deki node sayısı belirler. Connector tarafında partitioned read açılır, linklerde partition tipi (Hash, Entire, Same) seçilir. Bir job'a özel ortam değişkeni gerekiyorsa (örneğin $APT_DUMP_SCORE) parametre panelindeki "Add environmental variable" ile eklenir.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage.html (partitioning konusu)

## Tüm kolonları eşlemeden, seçerek aktarım yapabilir miyiz?

Evet. Transformer veya connector'ın Output/Mapping ekranında auto-map yerine elle eşleme yapılır; yalnız bağlanan kolonlar hedefe gider. Önemli bir kural: SQL değiştirildiğinde Output → Columns şeması da güncellenmeli. Connector kolonları isimle değil sırayla okur; SQL dört kolon dönerken şemada beş kolon tanımlıysa "Column index out of range" hatası alınır.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage.html (Transformer konusu)

## Bir adımın sonucunu değişkene atayıp sonraki adımda kullanabilir miyiz?

Pipeline'da bir düğümün çıktısı, sonraki job'ın parametresine "Select from another node" ile bağlanır — döngüde Item ve Counter çıktıları da aynı yolla kullanılır. Daha karmaşık senaryolarda CEL ifadeleriyle user variable kurulabilir. Akışın içinde ise Lookup ile kolon getirmek, Transformer stage variable veya SP parametresi kullanılır.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/orchestrating-flows.html

## Tarih, job adı gibi sistem bilgilerini kolon olarak yazabilir miyiz?

Evet. DSJobName, DSJobStartTimestamp, DSProjectName gibi makrolar ve Transformer'da CurrentDate(), CurrentTimestamp(), @INROWNUM, @PARTITIONNUM hazır gelir. Tipik kullanım audit kolonlarıdır: her satır hangi job tarafından ne zaman yüklendiğini kendi üzerinde taşır, sorun çıktığında log aramaya gerek kalmaz.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/using_parameters.html

## Farklı iş adımlarını tek akışta birleştirebilir miyiz?

Orchestration Pipeline tam bunun için: job, script, koşul ve döngü düğümleri kanvasta dizilir, sıra ve koşula göre çalışır. Pipeline koşuları kullanıcının IBM Cloud API anahtarıyla tetiklenir; bu sayede uzun koşular oturumdan bağımsız devam eder.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/orchestrating-flows.html

## Bir adım başarısız olursa haber alabilir miyiz? Mail atabilir miyiz?

Bildirim üç katmanda çözülür; palette hazır bir "mail düğümü" aramayın, bu ortamda yok:

1. Pipeline'da koşullu dal: iki düğüm arasındaki linke Condition tanımlanır. Condition response tipi, üst düğümün bitiş durumuna bakar (Completed, Completed with warnings, Completed with errors, Failed, Cancelled); Failed işaretlenirse akış yalnız hata durumunda o dala girer, sağlıklı koşuda dal Skipped kalır. Fallback seçeneği, hiçbir koşul tutmadığında düşülen dalı tanımlar — bir tür else bloğu.
2. Job bildirimi: Edit job sihirbazındaki Notify adımından Success/Warning/Failure için ayrı ayrı bildirim açılır. Üretim alışkanlığı yalnız Failure ve Warning'i açmaktır — başarı sessiz, sorun gürültülü.
3. Databand (Data Observability): süre veya satır sayısı sapması gibi eşik bazlı uyarıları e-posta veya Slack'e gönderir.

https://dataplatform.cloud.ibm.com/docs/content/wsj/analyze-data/ml-orchestration-conditions.html

## Ayrıntılı zamanlama ve izleme neler sunuyor?

Zamanlama Edit job sihirbazında: başlangıç, tekrar sıklığı, hariç günler, plan bitişi. Aynı sihirbazda uyarı seline karşı "End job after 100 warnings" eşiği ve koşu geçmişinin saklama süresi de ayarlanır. İzleme merkezi Job Details sayfasıdır: başarı/başarısızlık sayacı, koşu süreleri ve ortalamayla kıyas. Sapma bazlı proaktif uyarı Databand'in işidir.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/databand-observability-datastage.html

## Yeni gelen kayıt eklensin, değişen güncellensin — upsert yapabilir miyiz?

Evet, tek ayarla: hedef connector'da Write mode = Merge seçilir (SQL Server connector'ında upsert'in adı budur; bazı connector'larda "Update then insert" olarak geçer) ve Key column names alanına anahtar yazılır. Motor her satır için anahtara bakar: hedefte varsa günceller, yoksa ekler — MERGE cümlesini kendisi üretir. Table action Append kalmalı. Daha karmaşık fark senaryoları için Change Capture stage var.
https://dataplatform.cloud.ibm.com/docs/content/dstage/dsnav/topics/datastage-connectors.html

## Değişiklik tarihçesini kaybetmeden saklayabilir miyiz? (SCD Type 2)

Evet, bunun için yerleşik bir SCD stage var. Klasik UPDATE eski bilgiyi ezer; SCD Type 2 ise eski kaydın geçerlilik tarihini kapatır ve değişikliği yeni bir satır olarak açar — tarih sorulabilir kalır. Kurulumun bilinmesi gereken beş noktası:

1. Dört parça gerekir: kaynak (güncel veri), referans (tarihçe tablosunun yalnız aktif kayıtları — kesikli çizgiyle bağlanır), SCD stage ve hedef. Stage iki çıkış ister: boyut güncelleme linki hedefe gider; ikinci çıkış, surrogate key eklenmiş veri akışıdır ve fact tablosunu beslemek içindir (demo ortamında Peek'e bağlanabilir).
2. Lookup sekmesinde her kolona rolü verilir: iş anahtarı Business key, izlenen kolon Type 2, dönem tarihleri Effective/Expiration Date, güncellik bayrağı Current indicator, surrogate key kolonu Surrogate key. İzlenmeyecek kolonlara Type 1 verilir ("değişirse üzerine yaz, tarihçe açma"). Rolsüz kolon bırakılmaz — derleme "no derivation" hatasıyla durur.
3. Boyut güncelleme linkinin kolon listesinde her rolün değeri tanımlanır: açılan satır için NextSurrogateKey(), CurrentDate(), "9999-12-31" ve 1; kapatan güncelleme için Expire alanlarında CurrentDate() ve 0.
4. Surrogate key bir state dosyasından beslenir ama SCD bu dosyayı kendisi yaratmaz. Ayrı bir Surrogate Key Generator job'ı (Key source action = Create, aynı dosya adıyla) bir kez koşulur; üretimde bu, pipeline'ın ilk adımı olur. İkinci kez koşarsa "File exists" der — bu hata değil, sayacın yanlışlıkla sıfırlanmasını önleyen korumadır.
5. Hedefte Write mode = Merge ve anahtar surrogate key olmalıdır, iş anahtarı değil: bir kaydın birden çok dönemi olur, iş anahtarıyla güncelleme tüm dönemleri ezer. Table action Append kalır — tarihçe tablosu truncate edilmez.

Sağlam test yöntemi iki koşudur: önce değişikliksiz koşulur (hedefe sıfır satır gitmeli — stage boş yere çalışmaz), sonra bir kayıt değiştirilip tekrar koşulur (hedefe iki satır: kapatma güncellemesi ve açılış eklemesi).
https://dataplatform.cloud.ibm.com/docs/content/dstage/com.ibm.swg.im.iis.ds.parjob.dev.doc/topics/c_parjdev_Slowly_Changing_Dimension_Stage.html

## PostgreSQL'e bağlanabilir miyiz?

Evet, natif connector var — üstelik altı varyantla: saf PostgreSQL, Azure PostgreSQL, Amazon Aurora, Amazon RDS, Google AlloyDB ve IBM Cloud Databases. Form alanları SQL Server'la aynı mantıktadır: host, port (5432), database, kullanıcı, SSL. Platform bağlantısı olarak da kurulabilir.
https://dataplatform.cloud.ibm.com/docs/content/wsj/manage-data/conn-postgresql.html

## Elasticsearch'ten veri çekebilir miyiz?

Evet, natif Elasticsearch connector'ı index'lerdeki JSON dokümanları kaynak olarak okur; hedef herhangi bir veritabanı olabilir. Sürüm notları: v7 öncesi ES'te okuma 10.000 satırla sınırlıdır, v8.15.0 desteklenmez. Canlı denemek için çalışan bir ES örneği gerekir.
https://dataplatform.cloud.ibm.com/docs/content/wsj/manage-data/conn-elastic.html
