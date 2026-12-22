-- SQL Server 2019+. Run in an empty test database (dbo.DemoOrders is dropped and recreated).
-- All data is synthetic.
DROP TABLE IF EXISTS dbo.DemoOrders;
CREATE TABLE dbo.DemoOrders (
    Id         int IDENTITY PRIMARY KEY,
    CustomerId int           NOT NULL,
    CreatedAt  datetime2(0)  NOT NULL,
    Amount     decimal(12,2) NOT NULL,
    Note       char(200)     NOT NULL DEFAULT 'x'
);

INSERT dbo.DemoOrders (CustomerId, CreatedAt, Amount)
SELECT TOP (1000000)
       ABS(CHECKSUM(NEWID())) % 5000,
       DATEADD(MINUTE, -(ABS(CHECKSUM(NEWID())) % 1576800), '2026-12-01'),
       ABS(CHECKSUM(NEWID())) % 100000 / 100.0
FROM sys.all_objects a CROSS JOIN sys.all_objects b;
GO

SET STATISTICS IO, TIME ON;

-- BEFORE: a function on the column and no suitable index, so the whole table is scanned.
SELECT COUNT(*) AS Adet, SUM(Amount) AS Toplam
FROM dbo.DemoOrders
WHERE CustomerId = 42 AND YEAR(CreatedAt) = 2026;
GO

CREATE INDEX IX_DemoOrders_Customer_Date
    ON dbo.DemoOrders (CustomerId, CreatedAt) INCLUDE (Amount);
GO

-- AFTER: range predicate + covering index, so only the matching rows are read.
SELECT COUNT(*) AS Adet, SUM(Amount) AS Toplam
FROM dbo.DemoOrders
WHERE CustomerId = 42 AND CreatedAt >= '2026-01-01' AND CreatedAt < '2027-01-01';
GO
