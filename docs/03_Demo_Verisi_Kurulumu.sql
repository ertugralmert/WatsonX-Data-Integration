/* ============================================================================
   03_Demo_Verisi_Kurulumu.sql
   IBM watsonx.data integration · DataStage — Demo Ortamı Veri Kurulumu
   Hedef: Azure SQL Database (EGITIM_DS)  ·  Araç: VS Code + MSSQL eklentisi

   NASIL ÇALIŞTIRILIR:
     1) VS Code'da EGITIM_DS'ye bağlanın (bkz. 02_VSCode_MSSQL_Baglanti.md)
     2) Bu dosyayı açın; sağ alttan dil modu = SQL, bağlantı = EGITIM_DS
     3) ▶ Execute (Ctrl+Shift+E). Script idempotenttir: tekrar çalıştırılabilir
        ve ortamı her zaman "demo başlangıcı" durumuna getirir.

   ÖNEMLİ: Bu script, demo dokümanındaki (11 demo) koşu loglarıyla BİREBİR aynı
   sayıları üretir: 10 müşteri, Ankara = 3, 12 sipariş (+1 canlı eklenen),
   tarihçe = 10 aktif kayıt. Veri bilerek "kusurlu" bırakılmıştır (boş şehir,
   eşleşmeyen sipariş); demolardaki hata senaryoları bu kayıtlara dayanır —
   DÜZELTMEYİN. Hangi kusurun hangi demoya bağlandığı 03_Demo_Verisi_Aciklama.md
   dosyasındadır.
   ============================================================================ */

/* ---------------------------------------------------------------------------
   0) TEMİZLİK (idempotent) — bağımlılık sırasına dikkat
   --------------------------------------------------------------------------- */
IF OBJECT_ID('dbo.usp_UpsertMusteriHedef','P') IS NOT NULL DROP PROCEDURE dbo.usp_UpsertMusteriHedef;
IF OBJECT_ID('dbo.usp_HedefiTemizle','P')     IS NOT NULL DROP PROCEDURE dbo.usp_HedefiTemizle;
IF OBJECT_ID('dbo.Siparisler','U')            IS NOT NULL DROP TABLE dbo.Siparisler;
IF OBJECT_ID('dbo.MusteriHedef','U')          IS NOT NULL DROP TABLE dbo.MusteriHedef;
IF OBJECT_ID('dbo.Musteriler_Tarihce','U')    IS NOT NULL DROP TABLE dbo.Musteriler_Tarihce;
IF OBJECT_ID('dbo.Musteriler','U')            IS NOT NULL DROP TABLE dbo.Musteriler;
GO

/* ---------------------------------------------------------------------------
   1) KAYNAK TABLO 1: dbo.Musteriler  (10 kayıt)
      Bilinçli tasarım kararları:
        · MusteriID (INT)        -> Siparisler tarafında adı FARKLI: Musteri_No
                                     (Demo 3: farklı isimli kolonlarla Lookup/join)
        · Sehir NULL (Burak)     -> Demo 1'de Peek çıktısında görünür; veri
                                     kalitesi anlatısının canlı örneği
        · Ankara = tam 3 müşteri -> Demo 2 pushdown kanıtı: 10 okunan / 3 dönen
        · MusteriID = 1 (Ahmet)  -> Demo 7'de canlı UPDATE ile Antalya yapılacak
        · MusteriID = 3 (Mehmet Kaya, İzmir) -> Demo 11 (SCD) taşınma senaryosu
   --------------------------------------------------------------------------- */
CREATE TABLE dbo.Musteriler (
    MusteriID    INT           NOT NULL PRIMARY KEY,
    Ad           NVARCHAR(50)  NOT NULL,
    Soyad        NVARCHAR(50)  NOT NULL,
    Sehir        NVARCHAR(50)  NULL,     -- NULL'a izin: veri kalitesi örneği için
    KayitTarihi  DATE          NULL
);
GO

INSERT INTO dbo.Musteriler (MusteriID, Ad, Soyad, Sehir, KayitTarihi) VALUES
 (1,  N'Ahmet',  N'Yılmaz', N'Ankara',   '2024-01-15'),  -- Demo 7'de Antalya olacak
 (2,  N'Zeynep', N'Demir',  N'Ankara',   '2024-02-03'),
 (3,  N'Mehmet', N'Kaya',   N'İzmir',    '2024-02-20'),  -- Demo 11 (SCD): Ankara'ya taşınacak
 (4,  N'Elif',   N'Şahin',  N'İstanbul', '2024-03-08'),
 (5,  N'Can',    N'Öztürk', N'İstanbul', '2024-03-25'),
 (6,  N'Derya',  N'Aydın',  N'Bursa',    '2024-04-11'),
 (7,  N'Selin',  N'Arslan', N'İstanbul', '2024-05-02'),
 (8,  N'Burak',  N'Çelik',  NULL,        '2024-05-19'),  -- BİLİNÇLİ KUSUR: Sehir NULL (Demo 1 / DQ)
 (9,  N'Aslı',   N'Koç',    N'İzmir',    '2024-06-06'),
 (10, N'Kerem',  N'Güneş',  N'Ankara',   '2024-06-24');
GO

/* ---------------------------------------------------------------------------
   2) KAYNAK TABLO 2: dbo.Siparisler  (12 kayıt + 1 canlı)
      · Musteri_No (ALT ÇİZGİLİ ve farklı ad) -> Musteriler.MusteriID'ye işaret
        eder ama adı farklıdır (Demo 3'ün ana konusu; alt çizgi sorusu S2)
      · SiparisID 1013 (Musteri_No=999) BURADA EKLENMEZ — Demo 3'ün reject
        senaryosunda canlı eklenir (aşağıda 6. bölümdeki hazır blok)
      · Tutarlar, Demo 6'daki ROW_NUMBER() sonuçlarıyla birebir aynıdır
   --------------------------------------------------------------------------- */
CREATE TABLE dbo.Siparisler (
    SiparisID     INT           NOT NULL PRIMARY KEY,
    Musteri_No    INT           NOT NULL,   -- FARKLI isim + alt çizgi (bilerek)
    Tutar         DECIMAL(10,2) NOT NULL,
    Adet          INT           NOT NULL,
    SiparisTarihi DATE          NOT NULL,
    Durum         NVARCHAR(10)  NOT NULL    -- 'TAMAM' | 'IPTAL'
);
GO

INSERT INTO dbo.Siparisler (SiparisID, Musteri_No, Tutar, Adet, SiparisTarihi, Durum) VALUES
 (1001, 1,  1250.00, 1, '2025-01-15', N'TAMAM'),
 (1002, 1,   300.50, 2, '2025-01-20', N'TAMAM'),
 (1003, 2,  2750.00, 1, '2025-01-22', N'TAMAM'),
 (1004, 3,   150.00, 1, '2025-02-05', N'TAMAM'),
 (1005, 4,   980.75, 1, '2025-02-18', N'IPTAL'),  -- yedek örnek: WHERE Durum <> 'IPTAL' örneği
 (1006, 4,  1100.00, 2, '2025-03-05', N'TAMAM'),
 (1007, 5,   450.00, 1, '2025-03-06', N'TAMAM'),
 (1008, 6,  3200.00, 3, '2025-03-08', N'TAMAM'),  -- yedek örnek: Adet=3 (Transformer loop örneği)
 (1009, 8,   720.25, 1, '2025-04-02', N'TAMAM'),
 (1010, 9,   640.00, 1, '2025-04-03', N'TAMAM'),
 (1011, 9,   210.00, 1, '2025-04-10', N'TAMAM'),
 (1012, 10, 1875.00, 1, '2025-04-15', N'TAMAM');
GO

/* ---------------------------------------------------------------------------
   3) HEDEF TABLO: dbo.MusteriHedef
      · Kolon adı MusteriNo (kaynakta MusteriID) -> Demo 4'ün "Invalid column
        name" dersi buna dayanır: kaynak SQL'de alias + link şeması düzeltmesi
      · Email kolonu hedefte VAR ama kaynakta YOK -> Demo 5'te bilerek
        eşlenmez, NULL kalır (seçici eşleme kanıtı)
      · YuklemeZamani / KaynakJob -> Demo 5'in audit kolonları; Demo 4'te NULL
        kalırlar (connector yalnız link'teki kolonlara INSERT üretir)
   --------------------------------------------------------------------------- */
CREATE TABLE dbo.MusteriHedef (
    MusteriNo     INT           NOT NULL,
    Ad            NVARCHAR(50)  NOT NULL,
    Soyad         NVARCHAR(50)  NOT NULL,
    Sehir         NVARCHAR(50)  NULL,
    KayitTarihi   DATE          NULL,
    Email         VARCHAR(100)  NULL,      -- kaynakta yok; Demo 5'te bilerek boş kalır
    YuklemeZamani DATETIME2     NULL,      -- Demo 5: CurrentTimestamp()
    KaynakJob     NVARCHAR(100) NULL       -- Demo 5: DSJobName makrosu
);
GO

/* ---------------------------------------------------------------------------
   4) SCD TABLOSU: dbo.Musteriler_Tarihce  (Demo 11)
      · TarihceID  -> surrogate key (IDENTITY; SCD stage NextSurrogateKey()
                      üretir, kimlik kolonu ilk yüklemeyi kolaylaştırır)
      · MusteriID  -> business key
      · GecerliBaslangic / GecerliBitis / AktifMi -> Type 2 dönem kolonları
      İlk yükleme: Musteriler'in bugünkü fotoğrafı, 2024-01-01 başlangıcıyla.
      Surrogate key dosyası için başlangıç değeri = 11 (tabloda 10 kayıt var).
   --------------------------------------------------------------------------- */
CREATE TABLE dbo.Musteriler_Tarihce (
    TarihceID        INT          IDENTITY(1,1) PRIMARY KEY,
    MusteriID        INT          NOT NULL,
    Ad               NVARCHAR(50) NOT NULL,
    Soyad            NVARCHAR(50) NOT NULL,
    Sehir            NVARCHAR(50) NULL,
    GecerliBaslangic DATE         NOT NULL,
    GecerliBitis     DATE         NOT NULL,
    AktifMi          BIT          NOT NULL
);
GO

INSERT INTO dbo.Musteriler_Tarihce (MusteriID, Ad, Soyad, Sehir, GecerliBaslangic, GecerliBitis, AktifMi)
SELECT MusteriID, Ad, Soyad, Sehir, '2024-01-01', '9999-12-31', 1
FROM dbo.Musteriler;
GO

/* ---------------------------------------------------------------------------
   5) STORED PROCEDURE'LER
   --------------------------------------------------------------------------- */

-- 5a) Girdisiz, "çalış ve bitir" SP — Demo 4: Before/After SQL ile çağrılır,
--     dummy input GEREKMEZ.
CREATE PROCEDURE dbo.usp_HedefiTemizle
AS
BEGIN
    SET NOCOUNT ON;   -- ÜRETİM NOTU: 'N rows affected' sayacını sustur (DataStage'i yanıltmasın)
    TRUNCATE TABLE dbo.MusteriHedef;
END;
GO

-- 5b) Satır-başına UPSERT SP — Demo 7'de değinilen "Write mode = Call procedure"
--     seçeneğinin canlı örneği (ileri seviye).
CREATE PROCEDURE dbo.usp_UpsertMusteriHedef
    @MusteriNo    INT,
    @Ad           NVARCHAR(50),
    @Soyad        NVARCHAR(50),
    @Sehir        NVARCHAR(50),
    @KayitTarihi  DATE
AS
BEGIN
    SET NOCOUNT ON;   -- ÜRETİM NOTU: bu OLMAZSA "yazıldı diyor ama veri yok" tuzağı yaşanır
    MERGE dbo.MusteriHedef AS h
    USING (SELECT @MusteriNo AS MusteriNo) AS k
        ON (h.MusteriNo = k.MusteriNo)
    WHEN MATCHED THEN
        UPDATE SET Ad = @Ad, Soyad = @Soyad, Sehir = @Sehir, KayitTarihi = @KayitTarihi
    WHEN NOT MATCHED THEN
        INSERT (MusteriNo, Ad, Soyad, Sehir, KayitTarihi)
        VALUES (@MusteriNo, @Ad, @Soyad, @Sehir, @KayitTarihi);
END;
GO

PRINT '=== Demo verisi kuruldu: 10 musteri, 12 siparis, tarihce 10 aktif kayit. ===';
PRINT '=== Dogrulama sorgulari 7. bolumde; canli demo bloklari 6. bolumde.      ===';
GO

/* ============================================================================
   6) CANLI DEMO BLOKLARI — sunum sırasında, ilgili anda tek tek çalıştırın
   ============================================================================ */

-- [Demo 3 — reject senaryosu] İlk koşuda reject 0 çıkar (veri "fazla temiz").
-- Bu satırı ekleyip tekrar koşun; 999 müşterisi olmadığı için sipariş reject
-- linkinden Peek_2'ye düşer:
-- INSERT INTO dbo.Siparisler VALUES (1013, 999, 555.00, 1, '2025-05-01', N'TAMAM');

-- [Demo 7 — upsert kanıtı] İlk koşudan SONRA kaynakta Ahmet'in şehrini değiştirin,
-- job'ı tekrar koşun; hedefte satır sayısı 10 kalır ama Ahmet Antalya olur:
-- UPDATE dbo.Musteriler SET Sehir = N'Antalya' WHERE MusteriID = 1;

-- [Demo 11 — SCD senaryosu] İlk SCD koşusu değişikliksiz yapılır (hedefe 0 satır
-- gitmeli). Sonra Mehmet Kaya'yı taşıyın ve tekrar koşun; tarihçeye 2 satır
-- düşer (eski kaydın kapanışı + yeni dönem):
-- UPDATE dbo.Musteriler SET Sehir = N'Ankara' WHERE MusteriID = 3;

/* ============================================================================
   7) DOĞRULAMA SORGULARI — sorunu önce veride gösterin  (tek tek seçip Execute edin)
      Beklenen sayılar demo dokümanındaki loglarla birebir aynıdır.
   ============================================================================ */

-- Müşteri sayısı — BEKLENEN: 10
-- SELECT COUNT(*) AS Musteri_Sayisi FROM dbo.Musteriler;

-- Demo 2 (pushdown): Ankara filtresi — BEKLENEN: 3  (Ahmet, Zeynep, Kerem)
-- SELECT COUNT(*) AS Ankara_Satir FROM dbo.Musteriler WHERE Sehir = N'Ankara';

-- Demo 1 / veri kalitesi: boş şehir — BEKLENEN: 1 (Burak)
-- SELECT * FROM dbo.Musteriler WHERE Sehir IS NULL OR LTRIM(RTRIM(Sehir)) = N'';

-- Demo 3: sipariş sayısı — BEKLENEN: 12 (1013 eklendiyse 13)
-- SELECT COUNT(*) AS Siparis_Sayisi FROM dbo.Siparisler;

-- Demo 3: eşleşmesiz sipariş — 1013 eklenmeden BEKLENEN: 0; eklendikten sonra: 1
-- SELECT s.* FROM dbo.Siparisler s
--   LEFT JOIN dbo.Musteriler m ON s.Musteri_No = m.MusteriID
--   WHERE m.MusteriID IS NULL;

-- Demo 4/5/7: hedef tablo — kurulumdan hemen sonra BEKLENEN: 0
-- SELECT COUNT(*) AS Hedef_Satir FROM dbo.MusteriHedef;

-- Demo 5: audit kolonları ve bilerek boş bırakılan Email — D5 koşusundan sonra bakın
-- SELECT TOP 5 MusteriNo, Ad, Email, YuklemeZamani, KaynakJob FROM dbo.MusteriHedef;

-- Demo 7: upsert kanıtı — UPDATE + koşu sonrası BEKLENEN: 10 satır, Ahmet = Antalya
-- SELECT COUNT(*) AS Hedef_Satir FROM dbo.MusteriHedef;
-- SELECT MusteriNo, Ad, Sehir FROM dbo.MusteriHedef WHERE MusteriNo = 1;

-- Demo 11: tarihçe — kurulumdan sonra BEKLENEN: 10 aktif (GecerliBitis = 9999-12-31)
-- SELECT COUNT(*) AS Aktif_Kayit FROM dbo.Musteriler_Tarihce WHERE AktifMi = 1;

-- Demo 11: SCD koşusundan sonra Mehmet Kaya'nın iki dönemi — BEKLENEN: 2 satır
-- SELECT TarihceID, MusteriID, Ad, Soyad, Sehir, GecerliBaslangic, GecerliBitis, AktifMi
--   FROM dbo.Musteriler_Tarihce WHERE MusteriID = 3 ORDER BY GecerliBaslangic;

/* ============================================================================
   8) SIFIRLAMA BLOKLARI — demoyu baştan almak için
      (En temizi bu script'i komple tekrar çalıştırmaktır; aşağıdakiler
       tek tek geri almak isteyenler için.)
   ============================================================================ */

-- Demo 3 geri al: canlı eklenen siparişi sil
-- DELETE FROM dbo.Siparisler WHERE SiparisID = 1013;

-- Demo 7 geri al: Ahmet'i Ankara'ya döndür
-- UPDATE dbo.Musteriler SET Sehir = N'Ankara' WHERE MusteriID = 1;

-- Demo 11 geri al: Mehmet'i İzmir'e döndür + tarihçeyi ilk yükleme haline getir
-- UPDATE dbo.Musteriler SET Sehir = N'İzmir' WHERE MusteriID = 3;
-- DELETE FROM dbo.Musteriler_Tarihce;
-- DBCC CHECKIDENT ('dbo.Musteriler_Tarihce', RESEED, 0);
-- INSERT INTO dbo.Musteriler_Tarihce (MusteriID, Ad, Soyad, Sehir, GecerliBaslangic, GecerliBitis, AktifMi)
-- SELECT MusteriID, Ad, Soyad, Sehir, '2024-01-01', '9999-12-31', 1 FROM dbo.Musteriler;
-- NOT: Tarihçe sıfırlanınca surrogate key sayaç dosyası da (Surrogate Key
-- Generator init job'ı) yeniden koşulmalıdır — bkz. 04 numaralı doküman.

-- Hedefi boşalt (Demo 4 öncesi temiz başlangıç)
-- EXEC dbo.usp_HedefiTemizle;
