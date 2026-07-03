
-- AD SOYAD: Irmak Ersoy
-- PROJE ADI: NovaStore E-Ticaret Veri Yönetim Sistemi 
-- DOSYA: IrmakErsoy_NovaStore_FINAL.sql



-- VERİTABANI OLUŞTURMA

CREATE DATABASE NovaStoreDB;
GO

USE NovaStoreDB;
GO

-- TABLOLAR


CREATE TABLE Categories (
CategoryID INT IDENTITY(1,1) PRIMARY KEY,
CategoryName VARCHAR(50) NOT NULL
);
GO

CREATE TABLE Customers (
CustomerID INT IDENTITY(1,1) PRIMARY KEY,
FullName VARCHAR(50) NOT NULL,
City VARCHAR(20) NOT NULL,
Email VARCHAR(100) UNIQUE NOT NULL
);
GO

CREATE TABLE Products (
ProductID INT IDENTITY(1,1) PRIMARY KEY,
ProductName VARCHAR(100) NOT NULL,
Price DECIMAL(10,2) NOT NULL,
Stock INT DEFAULT 0,
CategoryID INT,
FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);
GO

CREATE TABLE Orders (
OrderID INT IDENTITY(1,1) PRIMARY KEY,
CustomerID INT,
OrderDate DATETIME DEFAULT GETDATE(),
TotalAmount DECIMAL(10,2) DEFAULT 0,
FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);
GO

CREATE TABLE OrderDetails (
DetailID INT IDENTITY(1,1) PRIMARY KEY,
OrderID INT,
ProductID INT,
Quantity INT NOT NULL,
UnitPrice DECIMAL(10,2) NOT NULL,
FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
GO

-- =========================
-- TRIGGER (OTOMATİK TOPLAM)
-- =========================

CREATE TRIGGER trg_UpdateTotalAmount
ON OrderDetails
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
SET NOCOUNT ON;

UPDATE Orders
SET TotalAmount = ISNULL((
SELECT SUM(Quantity * UnitPrice)
FROM OrderDetails
WHERE OrderDetails.OrderID = Orders.OrderID
), 0)
WHERE Orders.OrderID IN (
SELECT OrderID FROM inserted
UNION
SELECT OrderID FROM deleted
);
END;
GO

-- =========================
-- VERİ GİRİŞİ
-- =========================

INSERT INTO Categories VALUES
('Elektronik'),('Giyim'),('Kitap'),('Kozmetik'),('Ev ve Yaşam');
GO

INSERT INTO Products (ProductName, Price, Stock, CategoryID) VALUES
('Akıllı Telefon',35000,15,1),
('Kablosuz Kulaklık',2500,40,1),
('Dizüstü Bilgisayar',48000,8,1),
('Pamuklu Tişört',450,100,2),
('Kışlık Mont',2800,12,2),
('SQL Öğreniyorum Kitabı',350,50,3),
('Roman',180,25,3),
('Nemlendirici Krem',600,60,4),
('Parfüm',1500,18,4),
('Kahve Makinesi',4500,5,5),
('Yemek Takımı',3200,14,5),
('Çalışma Masası',1900,22,5);
GO

INSERT INTO Customers (FullName, City, Email) VALUES
('Ahmet Yılmaz','İstanbul','ahmet@mail.com'),
('Ayşe Kaya','Ankara','ayse@mail.com'),
('Mehmet Demir','İzmir','mehmet@mail.com'),
('Elif Çelik','Bursa','elif@mail.com'),
('Can Özkan','Zonguldak','can@mail.com'),
('Zeynep Yıldız','Antalya','zeynep@mail.com');
GO

-- =========================
-- ORDERS
-- =========================

INSERT INTO Orders (CustomerID, OrderDate) VALUES
(1,'2026-06-10 10:30:00'),
(2,'2026-06-12 14:15:00'),
(3,'2026-06-14 09:00:00'),
(4,'2026-06-15 18:45:00'),
(5,'2026-06-16 11:20:00'),
(1,'2026-06-17 16:00:00'),
(6,'2026-06-18 13:10:00'),
(2,'2026-06-18 20:30:00'),
(3,'2026-06-19 02:00:00');
GO

-- =========================
-- ORDER DETAILS (FİYAT SNAPSHOT)
-- =========================

INSERT INTO OrderDetails (OrderID, ProductID, Quantity, UnitPrice) VALUES
(1,1,1,35000),
(1,2,1,2500),

(2,4,1,450),

(3,3,1,48000),
(3,11,1,3200),

(4,9,1,1500),

(5,10,1,4500),
(5,6,1,350),

(6,6,1,350),

(7,8,1,600),

(8,5,1,2800),

(9,12,1,1900);
GO

-- =========================
-- VIEW (RAPOR)
-- =========================

CREATE VIEW vw_SiparisOzet AS
SELECT
C.FullName,
O.OrderDate,
P.ProductName,
OD.Quantity,
OD.UnitPrice,
(OD.Quantity * OD.UnitPrice) AS AraTutar
FROM Orders O
JOIN Customers C ON O.CustomerID = C.CustomerID
JOIN OrderDetails OD ON O.OrderID = OD.OrderID
JOIN Products P ON P.ProductID = OD.ProductID;
GO

-- =========================
-- TEST SORGULARI
-- =========================

SELECT * FROM Orders;
SELECT * FROM OrderDetails;
SELECT * FROM vw_SiparisOzet;
GO
-- =========================
-- BÖLÜM 3: SORGU VE ANALİZ (ZORUNLU RAPOR SORGULARI)
-- =========================

-- 1. Stok miktarı 20'den az olan ürünler
SELECT ProductName, Stock
FROM Products
WHERE Stock < 20
ORDER BY Stock DESC;

-- 2. Müşteri - Sipariş bilgisi (JOIN)
SELECT
C.FullName,
C.City,
O.OrderDate,
O.TotalAmount
FROM Customers C
INNER JOIN Orders O ON C.CustomerID = O.CustomerID;

-- 3. Belirli müşteri ürün detay raporu (JOIN zinciri)
SELECT
C.FullName,
P.ProductName,
P.Price,
CA.CategoryName
FROM Customers C
JOIN Orders O ON C.CustomerID = O.CustomerID
JOIN OrderDetails OD ON O.OrderID = OD.OrderID
JOIN Products P ON OD.ProductID = P.ProductID
JOIN Categories CA ON P.CategoryID = CA.CategoryID
WHERE C.FullName = 'Ahmet Yılmaz';

-- 4. Kategori bazlı ürün sayısı (GROUP BY)
SELECT
CA.CategoryName,
COUNT(P.ProductID) AS UrunSayisi
FROM Categories CA
LEFT JOIN Products P ON CA.CategoryID = P.CategoryID
GROUP BY CA.CategoryName;

-- 5. Müşteri bazlı toplam ciro (SUM + ORDER BY)
SELECT
C.FullName,
SUM(OD.Quantity * OD.UnitPrice) AS ToplamCiro
FROM Customers C
JOIN Orders O ON C.CustomerID = O.CustomerID
JOIN OrderDetails OD ON O.OrderID = OD.OrderID
GROUP BY C.FullName
ORDER BY ToplamCiro DESC;

-- 6. Siparişlerin kaç gün önce yapıldığını hesaplama
SELECT
OrderID,
OrderDate,
DATEDIFF(DAY, OrderDate, GETDATE()) AS GecenGun
FROM Orders;

-- =========================
-- BÖLÜM 4: BACKUP
-- =========================

BACKUP DATABASE NovaStoreDB
TO DISK = 'C:\Yedek\NovaStoreDB_Full.bak'
WITH FORMAT,
NAME = 'NovaStore Full Backup';