
-- 1. Création de la base
CREATE DATABASE Mining_DataWarehouse;
GO

USE Mining_DataWarehouse;
GO

-- 2. Création des dimensions
CREATE TABLE Dim_Date (
    DateKey INT PRIMARY KEY,
    FullDate DATE NOT NULL,
    DayNumber INT,
    MonthNumber INT,
    MonthName VARCHAR(20),
    QuarterNumber INT,
    YearNumber INT
);

CREATE TABLE Dim_Equipment (
    EquipmentKey INT IDENTITY(1,1) PRIMARY KEY,
    EquipmentID VARCHAR(50) NOT NULL,
    EquipmentName VARCHAR(100),
    EquipmentType VARCHAR(50),
    Department VARCHAR(100),
    StartDate DATE NOT NULL,
    EndDate DATE NULL,
    IsCurrent BIT NOT NULL
);

CREATE TABLE Dim_Shift (
    ShiftKey INT IDENTITY(1,1) PRIMARY KEY,
    ShiftID INT NOT NULL,
    ShiftName VARCHAR(50)
);

CREATE TABLE Dim_Site (
    SiteKey INT IDENTITY(1,1) PRIMARY KEY,
    SiteID VARCHAR(20) NOT NULL,
    SiteName VARCHAR(100)
);

CREATE TABLE Dim_Material (
    MaterialKey INT IDENTITY(1,1) PRIMARY KEY,
    MaterialID INT NOT NULL,
    MaterialType VARCHAR(50),
    MaterialCategory VARCHAR(50)
);

CREATE TABLE Dim_MaintenanceType (
    MaintenanceTypeKey INT IDENTITY(1,1) PRIMARY KEY,
    MaintenanceType VARCHAR(100) NOT NULL
);

-- 3. Création des tables de faits

CREATE TABLE Fact_Drilling (
    DrillingKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    DateKey INT NOT NULL,
    EquipmentKey INT NOT NULL,
    ShiftKey INT NOT NULL,
    SiteKey INT NOT NULL,
    ActualMeters DECIMAL(18,2),
    PlanMeters DECIMAL(18,2),

    FOREIGN KEY (DateKey) REFERENCES Dim_Date(DateKey),
    FOREIGN KEY (EquipmentKey) REFERENCES Dim_Equipment(EquipmentKey),
    FOREIGN KEY (ShiftKey) REFERENCES Dim_Shift(ShiftKey),
    FOREIGN KEY (SiteKey) REFERENCES Dim_Site(SiteKey)
);

CREATE TABLE Fact_Blasting (
    BlastingKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    DateKey INT NOT NULL,
    SiteKey INT NOT NULL,
    ZoneID VARCHAR(50),
    ActualTonnes DECIMAL(18,2),
    PlanTonnes DECIMAL(18,2),
    ActualHoles INT,
    PlanHoles INT,

    FOREIGN KEY (DateKey) REFERENCES Dim_Date(DateKey),
    FOREIGN KEY (SiteKey) REFERENCES Dim_Site(SiteKey)
);

CREATE TABLE Fact_Hauling (
    HaulingKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    CycleID VARCHAR(50) NOT NULL UNIQUE,
    DateKey INT NOT NULL,
    EquipmentKey INT NOT NULL,
    ShiftKey INT NOT NULL,
    SiteKey INT NOT NULL,
    MaterialKey INT NOT NULL,
    Tonnes DECIMAL(18,2),
    CycleTime DECIMAL(10,2),
    DumpTime DECIMAL(10,2),
    HangTime DECIMAL(10,2),

    FOREIGN KEY (DateKey) REFERENCES Dim_Date(DateKey),
    FOREIGN KEY (EquipmentKey) REFERENCES Dim_Equipment(EquipmentKey),
    FOREIGN KEY (ShiftKey) REFERENCES Dim_Shift(ShiftKey),
    FOREIGN KEY (SiteKey) REFERENCES Dim_Site(SiteKey),
    FOREIGN KEY (MaterialKey) REFERENCES Dim_Material(MaterialKey)
);

CREATE TABLE Fact_Production (
    ProductionKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    DateKey INT NOT NULL,
    SiteKey INT NOT NULL,
    MaterialKey INT NOT NULL,
    ActualTonnes DECIMAL(18,2),
    PlanTonnes DECIMAL(18,2),
    CuGrade DECIMAL(10,4),
    CuContained DECIMAL(18,2),

    FOREIGN KEY (DateKey) REFERENCES Dim_Date(DateKey),
    FOREIGN KEY (SiteKey) REFERENCES Dim_Site(SiteKey),
    FOREIGN KEY (MaterialKey) REFERENCES Dim_Material(MaterialKey)
);

CREATE TABLE Fact_Maintenance (
    MaintenanceKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    EventID VARCHAR(50) NOT NULL UNIQUE,
    DateKey INT NOT NULL,
    EquipmentKey INT NOT NULL,
    MaintenanceTypeKey INT NOT NULL,
    Downtime DECIMAL(10,2),
    OperatingTime DECIMAL(10,2),

    FOREIGN KEY (DateKey) REFERENCES Dim_Date(DateKey),
    FOREIGN KEY (EquipmentKey) REFERENCES Dim_Equipment(EquipmentKey),
    FOREIGN KEY (MaintenanceTypeKey)
        REFERENCES Dim_MaintenanceType(MaintenanceTypeKey)
);

-- 4. Chargement des dimensions avec les données synthétiques

-- DIM_DATE
INSERT INTO Dim_Date
VALUES
(20261218, '2026-12-18', 18, 12, 'December', 4, 2026),
(20261219, '2026-12-19', 19, 12, 'December', 4, 2026);

-- DIM_EQUIPMENT
INSERT INTO Dim_Equipment
(EquipmentID, EquipmentName, EquipmentType,
 Department, StartDate, EndDate, IsCurrent)
VALUES
('DRL001', 'Drill Rig 001', 'Drill', 'Mining A', '2026-01-01', NULL, 1),
('DRL002', 'Drill Rig 002', 'Drill', 'Mining A', '2026-01-01', NULL, 1),
('TRK001', 'Truck 001', 'Truck', 'Mining A', '2026-01-01', NULL, 1),
('TRK002', 'Truck 002', 'Truck', 'Mining A', '2026-01-01', NULL, 1),
('SHV001', 'Shovel 001', 'Shovel', 'Mining B', '2026-01-01', NULL, 1);

-- DIM_SHIFT
INSERT INTO Dim_Shift (ShiftID, ShiftName)
VALUES (1, 'Day Shift'), (2, 'Night Shift');

-- DIM_SITE
INSERT INTO Dim_Site (SiteID, SiteName)
VALUES ('KCC', 'KCC Mine'), ('MUT', 'Mutoshi Mine');

-- DIM_MATERIAL
INSERT INTO Dim_Material
(MaterialID, MaterialType, MaterialCategory)
VALUES
(1, 'Ore', 'Mineral'),
(2, 'Waste', 'Non-mineral');

-- DIM_MAINTENANCE_TYPE
INSERT INTO Dim_MaintenanceType (MaintenanceType)
VALUES ('Corrective'), ('Preventive');

-- 5. Chargement des tables de faits

-- DRILLING
INSERT INTO Fact_Drilling
(DateKey, EquipmentKey, ShiftKey, SiteKey,
 ActualMeters, PlanMeters)
VALUES
(20261218, 1, 1, 1, 450, 500),
(20261218, 2, 1, 1, 380, 400),
(20261218, 1, 2, 1, 520, 500),
(20261219, 2, 1, 2, 410, 450);

-- BLASTING
INSERT INTO Fact_Blasting
(DateKey, SiteKey, ZoneID, ActualTonnes, PlanTonnes,
 ActualHoles, PlanHoles)
VALUES
(20261218, 1, 'Z01', 12000, 12500, 120, 125),
(20261218, 1, 'Z02', 15000, 14000, 145, 140),
(20261219, 2, 'Z03', 10000, 11000, 100, 110);

-- HAULING
INSERT INTO Fact_Hauling
(CycleID, DateKey, EquipmentKey, ShiftKey, SiteKey,
 MaterialKey, Tonnes, CycleTime, DumpTime, HangTime)
VALUES
('C001', 20261218, 3, 1, 1, 1, 120, 32, 4, 3),
('C002', 20261218, 3, 1, 1, 2, 130, 30, 3, 2),
('C003', 20261218, 4, 2, 1, 1, 140, 35, 5, 4),
('C004', 20261219, 4, 1, 2, 2, 125, 31, 4, 3);

-- PRODUCTION
INSERT INTO Fact_Production
(DateKey, SiteKey, MaterialKey, ActualTonnes,
 PlanTonnes, CuGrade, CuContained)
VALUES
(20261218, 1, 1, 10000, 10500, 2.5, 250),
(20261218, 1, 2, 20000, 19000, 0, 0),
(20261219, 2, 1, 8500, 9000, 1.8, 153);

-- MAINTENANCE
INSERT INTO Fact_Maintenance
(EventID, DateKey, EquipmentKey, MaintenanceTypeKey,
 Downtime, OperatingTime)
VALUES
('M001', 20261218, 3, 1, 2, 22),
('M002', 20261218, 4, 2, 1, 23),
('M003', 20261219, 1, 1, 3, 20);
