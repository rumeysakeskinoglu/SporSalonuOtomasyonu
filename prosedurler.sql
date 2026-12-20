CREATE TRIGGER trg_UyeEklendiLog
ON Uyeler
AFTER INSERT
AS
BEGIN
    INSERT INTO IslemLoglari (IslemTuru, Aciklama)
    SELECT 'Yeni Üye', Ad + ' ' + Soyad + ' sisteme kayıt oldu.'
    FROM inserted;
END;
GO

CREATE TRIGGER trg_VKI_Ve_AntrenmanHesapla
ON Olcumler
AFTER INSERT, UPDATE
AS
BEGIN
    IF UPDATE(Kilo) OR UPDATE(BoyCm)
    BEGIN
        UPDATE o
        SET 
            o.VKI = CAST(i.Kilo / POWER(i.BoyCm / 100.0, 2) AS DECIMAL(5,2)),
            o.OnerilenAntrenman = 
                CASE 
                    WHEN (i.Kilo / POWER(i.BoyCm / 100.0, 2)) < 18.5 
                        THEN 'Zayıf: Haftada 3 gün, 40-45 dk hafif ağırlık ve kuvvet.'
                    WHEN (i.Kilo / POWER(i.BoyCm / 100.0, 2)) < 25 
                        THEN 'Normal: Haftada 3-4 gün, 45-60 dk karma (ağırlık + kardiyo).'
                    WHEN (i.Kilo / POWER(i.BoyCm / 100.0, 2)) < 30 
                        THEN 'Fazla Kilolu: Haftada 4 gün, 60 dk (30 dk kardiyo + 30 dk kuvvet).'
                    ELSE 
                        'Yüksek VKİ: Haftada 4-5 gün, 45-60 dk düşük tempolu kardiyo ve yürüyüş.'
                END
        FROM Olcumler o
        INNER JOIN inserted i ON o.OlcumID = i.OlcumID;
    END
END;
GO
CREATE PROCEDURE sp_UyeEkle
    @Ad NVARCHAR(50),
    @Soyad NVARCHAR(50),
    @Telefon NVARCHAR(20)
AS
BEGIN
    INSERT INTO Uyeler (Ad, Soyad, Telefon) VALUES (@Ad, @Soyad, @Telefon);
    SELECT SCOPE_IDENTITY() AS YeniUyeID;
END;
GO

CREATE PROCEDURE sp_UyeleriListele
AS
BEGIN
    SELECT UyeID, Ad, Soyad, Telefon, KayitTarihi FROM Uyeler;
END;
GO

CREATE PROCEDURE sp_UyeGuncelle
    @UyeID INT,
    @Ad NVARCHAR(50),
    @Soyad NVARCHAR(50),
    @Telefon NVARCHAR(20)
AS
BEGIN
    UPDATE Uyeler SET Ad = @Ad, Soyad = @Soyad, Telefon = @Telefon
    WHERE UyeID = @UyeID;
END;
GO

CREATE PROCEDURE sp_UyeSil
    @UyeID INT
AS
BEGIN
    DELETE FROM Uyeler WHERE UyeID = @UyeID;
END;
GO
CREATE PROCEDURE sp_OlcumEkle
    @UyeID INT,
    @Kilo DECIMAL(5,2),
    @BoyCm INT
AS
BEGIN
    INSERT INTO Olcumler (UyeID, Kilo, BoyCm) VALUES (@UyeID, @Kilo, @BoyCm);
END;
GO

CREATE PROCEDURE sp_OlcumleriListele
AS
BEGIN
    SELECT o.OlcumID, u.Ad + ' ' + u.Soyad AS UyeAdi, o.Kilo, o.BoyCm, o.VKI, o.OnerilenAntrenman, o.OlcumTarihi
    FROM Olcumler o
    INNER JOIN Uyeler u ON o.UyeID = u.UyeID;
END;
GO

CREATE PROCEDURE sp_OlcumGuncelle
    @OlcumID INT,
    @Kilo DECIMAL(5,2),
    @BoyCm INT
AS
BEGIN
    UPDATE Olcumler SET Kilo = @Kilo, BoyCm = @BoyCm WHERE OlcumID = @OlcumID;
END;
GO

CREATE PROCEDURE sp_OlcumSil
    @OlcumID INT
AS
BEGIN
    DELETE FROM Olcumler WHERE OlcumID = @OlcumID;
END;
GO
CREATE PROCEDURE sp_RandevuEkle
    @UyeID INT,
    @RandevuTarihi DATETIME
AS
BEGIN
    INSERT INTO Randevular (UyeID, RandevuTarihi) VALUES (@UyeID, @RandevuTarihi);
END;
GO

CREATE PROCEDURE sp_RandevulariListele
AS
BEGIN
    SELECT r.RandevuID, u.Ad + ' ' + u.Soyad AS UyeAdi, r.RandevuTarihi, r.Durum
    FROM Randevular r
    INNER JOIN Uyeler u ON r.UyeID = u.UyeID;
END;
GO

CREATE PROCEDURE sp_RandevuDurumGuncelle
    @RandevuID INT,
    @Durum NVARCHAR(30)
AS
BEGIN
    UPDATE Randevular SET Durum = @Durum WHERE RandevuID = @RandevuID;
END;
GO

CREATE PROCEDURE sp_RandevuSil
    @RandevuID INT
AS
BEGIN
    DELETE FROM Randevular WHERE RandevuID = @RandevuID;
END;
GO
CREATE PROCEDURE sp_Rapor_EnCokRandevuAlanUye
AS
BEGIN
    SELECT TOP 1 u.Ad + ' ' + u.Soyad AS UyeAdi, COUNT(r.RandevuID) AS ToplamRandevu
    FROM Uyeler u
    INNER JOIN Randevular r ON u.UyeID = r.UyeID
    GROUP BY u.UyeID, u.Ad, u.Soyad
    ORDER BY ToplamRandevu DESC;
END;
GO
CREATE PROCEDURE sp_Rapor_EnYuksekVKI
AS
BEGIN
    SELECT TOP 1 u.Ad + ' ' + u.Soyad AS UyeAdi, o.Kilo, o.BoyCm, o.VKI, o.OnerilenAntrenman
    FROM Olcumler o
    INNER JOIN Uyeler u ON o.UyeID = u.UyeID
    ORDER BY o.VKI DESC;
END;
GO
CREATE PROCEDURE sp_Rapor_GenelIstatistik
AS
BEGIN
    SELECT 
        COUNT(DISTINCT u.UyeID) AS ToplamUyeSayisi,
        CAST(AVG(o.Kilo) AS DECIMAL(5,2)) AS OrtalamaKilo,
        CAST(AVG(o.VKI) AS DECIMAL(5,2)) AS OrtalamaVKI
    FROM Uyeler u
    LEFT JOIN Olcumler o ON u.UyeID = o.UyeID;
END;
GO