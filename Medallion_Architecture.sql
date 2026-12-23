-- =========================================================
-- MINING DATA WAREHOUSE
-- MEDALLION ARCHITECTURE
- Bronze : données brutes, avec quelques colonnes techniques de traçabilité.
- Silver : données nettoyées et standardisées.
- Gold : dimensions et tables de faits prêtes pour Power BI et les analyses.

-- Couche	Jointures / relations	Objectif
-- Bronze:	Pas de clés étrangères	Conserver les données brutes
-- Silver:	Relations vérifiées et données nettoyées	Assurer la cohérence des données
-- Gold:	Relations entre Facts et Dimensions	Construire le modèle en étoile pour Power BI
-- =========================================================

CREATE DATABASE Mining_DataWarehouse;
GO

USE Mining_DataWarehouse;
GO

-- Create Medallion schemas
CREATE SCHEMA Bronze;
GO

CREATE SCHEMA Silver;
GO

CREATE SCHEMA Gold;
GO

  
-- Création des 11 tables Bronze

/* =========================================
   1. DIMENSION TABLES - BRONZE
   ========================================= */

CREATE TABLE Bronze.Dim_Date_Raw
(
    DateKey INT NULL,
    FullDate DATE NULL,
    DayNumber INT NULL,
    MonthNumber INT NULL,
    MonthName VARCHAR(20) NULL,
    QuarterNumber INT NULL,
    YearNumber INT NULL
);
GO

CREATE TABLE Bronze.Dim_Equipment_Raw
(
    EquipmentKey INT NULL,
    EquipmentID VARCHAR(50) NULL,
    EquipmentName VARCHAR(100) NULL,
    EquipmentType VARCHAR(50) NULL,
    Department VARCHAR(100) NULL,
    StartDate DATE NULL,
    EndDate DATE NULL,
    IsCurrent BIT NULL
);
GO

CREATE TABLE Bronze.Dim_Shift_Raw
(
    ShiftKey INT NULL,
    ShiftID INT NULL,
    ShiftName VARCHAR(50) NULL
);
GO

CREATE TABLE Bronze.Dim_Site_Raw
(
    SiteKey INT NULL,
    SiteID VARCHAR(20) NULL,
    SiteName VARCHAR(100) NULL
);
GO

CREATE TABLE Bronze.Dim_Material_Raw
(
    MaterialKey INT NULL,
    MaterialID INT NULL,
    MaterialType VARCHAR(50) NULL,
    MaterialCategory VARCHAR(50) NULL
);
GO

CREATE TABLE Bronze.Dim_MaintenanceType_Raw
(
    MaintenanceTypeKey INT NULL,
    MaintenanceType VARCHAR(100) NULL
);
GO


/* =========================================
   2. FACT TABLES - BRONZE
   ========================================= */

CREATE TABLE Bronze.Fact_Drilling_Raw
(
    DrillingKey BIGINT NULL,
    DateKey INT NULL,
    EquipmentKey INT NULL,
    ShiftKey INT NULL,
    SiteKey INT NULL,
    ActualMeters DECIMAL(18,2) NULL,
    PlanMeters DECIMAL(18,2) NULL
);
GO

CREATE TABLE Bronze.Fact_Blasting_Raw
(
    BlastingKey BIGINT NULL,
    DateKey INT NULL,
    SiteKey INT NULL,
    ZoneID VARCHAR(50) NULL,
    ActualTonnes DECIMAL(18,2) NULL,
    PlanTonnes DECIMAL(18,2) NULL,
    ActualHoles INT NULL,
    PlanHoles INT NULL
);
GO

CREATE TABLE Bronze.Fact_Hauling_Raw
(
    HaulingKey BIGINT NULL,
    CycleID VARCHAR(50) NULL,
    DateKey INT NULL,
    EquipmentKey INT NULL,
    ShiftKey INT NULL,
    SiteKey INT NULL,
    MaterialKey INT NULL,
    Tonnes DECIMAL(18,2) NULL,
    CycleTime DECIMAL(10,2) NULL,
    DumpTime DECIMAL(10,2) NULL,
    HangTime DECIMAL(10,2) NULL
);
GO

CREATE TABLE Bronze.Fact_Production_Raw
(
    ProductionKey BIGINT NULL,
    DateKey INT NULL,
    SiteKey INT NULL,
    MaterialKey INT NULL,
    ActualTonnes DECIMAL(18,2) NULL,
    PlanTonnes DECIMAL(18,2) NULL,
    CuGrade DECIMAL(10,4) NULL,
    CuContained DECIMAL(18,2) NULL
);
GO

CREATE TABLE Bronze.Fact_Maintenance_Raw
(
    MaintenanceKey BIGINT NULL,
    EventID VARCHAR(50) NULL,
    DateKey INT NULL,
    EquipmentKey INT NULL,
    MaintenanceTypeKey INT NULL,
    Downtime DECIMAL(10,2) NULL,
    OperatingTime DECIMAL(10,2) NULL
);
GO


-- Vérifier les tables
SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'Bronze'
ORDER BY TABLE_NAME;
GO


--2 Créer les 11 tables Silver


CREATE TABLE Silver.Dim_Date
(
    DateKey INT NOT NULL PRIMARY KEY,
    FullDate DATE NOT NULL,
    DayNumber INT,
    MonthNumber INT,
    MonthName VARCHAR(20),
    QuarterNumber INT,
    YearNumber INT
);
GO

CREATE TABLE Silver.Dim_Equipment
(
    EquipmentKey INT NOT NULL PRIMARY KEY,
    EquipmentID VARCHAR(50) NOT NULL,
    EquipmentName VARCHAR(100),
    EquipmentType VARCHAR(50),
    Department VARCHAR(100),
    StartDate DATE NOT NULL,
    EndDate DATE,
    IsCurrent BIT NOT NULL
);
GO

CREATE TABLE Silver.Dim_Shift
(
    ShiftKey INT NOT NULL PRIMARY KEY,
    ShiftID INT NOT NULL,
    ShiftName VARCHAR(50)
);
GO

CREATE TABLE Silver.Dim_Site
(
    SiteKey INT NOT NULL PRIMARY KEY,
    SiteID VARCHAR(20) NOT NULL,
    SiteName VARCHAR(100)
);
GO

CREATE TABLE Silver.Dim_Material
(
    MaterialKey INT NOT NULL PRIMARY KEY,
    MaterialID INT NOT NULL,
    MaterialType VARCHAR(50),
    MaterialCategory VARCHAR(50)
);
GO

CREATE TABLE Silver.Dim_MaintenanceType
(
    MaintenanceTypeKey INT NOT NULL PRIMARY KEY,
    MaintenanceType VARCHAR(100) NOT NULL
);
GO


CREATE TABLE Silver.Fact_Drilling
(
    DrillingKey BIGINT NOT NULL PRIMARY KEY,
    DateKey INT NOT NULL,
    EquipmentKey INT NOT NULL,
    ShiftKey INT NOT NULL,
    SiteKey INT NOT NULL,
    ActualMeters DECIMAL(18,2),
    PlanMeters DECIMAL(18,2)
);
GO

CREATE TABLE Silver.Fact_Blasting
(
    BlastingKey BIGINT NOT NULL PRIMARY KEY,
    DateKey INT NOT NULL,
    SiteKey INT NOT NULL,
    ZoneID VARCHAR(50),
    ActualTonnes DECIMAL(18,2),
    PlanTonnes DECIMAL(18,2),
    ActualHoles INT,
    PlanHoles INT
);
GO

CREATE TABLE Silver.Fact_Hauling
(
    HaulingKey BIGINT NOT NULL PRIMARY KEY,
    CycleID VARCHAR(50) NOT NULL,
    DateKey INT NOT NULL,
    EquipmentKey INT NOT NULL,
    ShiftKey INT NOT NULL,
    SiteKey INT NOT NULL,
    MaterialKey INT NOT NULL,
    Tonnes DECIMAL(18,2),
    CycleTime DECIMAL(10,2),
    DumpTime DECIMAL(10,2),
    HangTime DECIMAL(10,2),
    CONSTRAINT UQ_Silver_Hauling_CycleID UNIQUE (CycleID)
);
GO

CREATE TABLE Silver.Fact_Production
(
    ProductionKey BIGINT NOT NULL PRIMARY KEY,
    DateKey INT NOT NULL,
    SiteKey INT NOT NULL,
    MaterialKey INT NOT NULL,
    ActualTonnes DECIMAL(18,2),
    PlanTonnes DECIMAL(18,2),
    CuGrade DECIMAL(10,4),
    CuContained DECIMAL(18,2)
);
GO

CREATE TABLE Silver.Fact_Maintenance
(
    MaintenanceKey BIGINT NOT NULL PRIMARY KEY,
    EventID VARCHAR(50) NOT NULL,
    DateKey INT NOT NULL,
    EquipmentKey INT NOT NULL,
    MaintenanceTypeKey INT NOT NULL,
    Downtime DECIMAL(10,2),
    OperatingTime DECIMAL(10,2),
    CONSTRAINT UQ_Silver_Maintenance_EventID UNIQUE (EventID)
);
GO

-- Créer les relations entre les tables

/* FACT DRILLING */
ALTER TABLE Silver.Fact_Drilling
ADD CONSTRAINT FK_Silver_Drilling_Date
FOREIGN KEY (DateKey)
REFERENCES Silver.Dim_Date(DateKey);

ALTER TABLE Silver.Fact_Drilling
ADD CONSTRAINT FK_Silver_Drilling_Equipment
FOREIGN KEY (EquipmentKey)
REFERENCES Silver.Dim_Equipment(EquipmentKey);

ALTER TABLE Silver.Fact_Drilling
ADD CONSTRAINT FK_Silver_Drilling_Shift
FOREIGN KEY (ShiftKey)
REFERENCES Silver.Dim_Shift(ShiftKey);

ALTER TABLE Silver.Fact_Drilling
ADD CONSTRAINT FK_Silver_Drilling_Site
FOREIGN KEY (SiteKey)
REFERENCES Silver.Dim_Site(SiteKey);
GO

/* FACT BLASTING */
ALTER TABLE Silver.Fact_Blasting
ADD CONSTRAINT FK_Silver_Blasting_Date
FOREIGN KEY (DateKey)
REFERENCES Silver.Dim_Date(DateKey);

ALTER TABLE Silver.Fact_Blasting
ADD CONSTRAINT FK_Silver_Blasting_Site
FOREIGN KEY (SiteKey)
REFERENCES Silver.Dim_Site(SiteKey);
GO

/* FACT HAULING */
ALTER TABLE Silver.Fact_Hauling
ADD CONSTRAINT FK_Silver_Hauling_Date
FOREIGN KEY (DateKey)
REFERENCES Silver.Dim_Date(DateKey);

ALTER TABLE Silver.Fact_Hauling
ADD CONSTRAINT FK_Silver_Hauling_Equipment
FOREIGN KEY (EquipmentKey)
REFERENCES Silver.Dim_Equipment(EquipmentKey);

ALTER TABLE Silver.Fact_Hauling
ADD CONSTRAINT FK_Silver_Hauling_Shift
FOREIGN KEY (ShiftKey)
REFERENCES Silver.Dim_Shift(ShiftKey);

ALTER TABLE Silver.Fact_Hauling
ADD CONSTRAINT FK_Silver_Hauling_Site
FOREIGN KEY (SiteKey)
REFERENCES Silver.Dim_Site(SiteKey);

ALTER TABLE Silver.Fact_Hauling
ADD CONSTRAINT FK_Silver_Hauling_Material
FOREIGN KEY (MaterialKey)
REFERENCES Silver.Dim_Material(MaterialKey);
GO

/* FACT PRODUCTION */
ALTER TABLE Silver.Fact_Production
ADD CONSTRAINT FK_Silver_Production_Date
FOREIGN KEY (DateKey)
REFERENCES Silver.Dim_Date(DateKey);

ALTER TABLE Silver.Fact_Production
ADD CONSTRAINT FK_Silver_Production_Site
FOREIGN KEY (SiteKey)
REFERENCES Silver.Dim_Site(SiteKey);

ALTER TABLE Silver.Fact_Production
ADD CONSTRAINT FK_Silver_Production_Material
FOREIGN KEY (MaterialKey)
REFERENCES Silver.Dim_Material(MaterialKey);
GO

/* FACT MAINTENANCE */
ALTER TABLE Silver.Fact_Maintenance
ADD CONSTRAINT FK_Silver_Maintenance_Date
FOREIGN KEY (DateKey)
REFERENCES Silver.Dim_Date(DateKey);

ALTER TABLE Silver.Fact_Maintenance
ADD CONSTRAINT FK_Silver_Maintenance_Equipment
FOREIGN KEY (EquipmentKey)
REFERENCES Silver.Dim_Equipment(EquipmentKey);

ALTER TABLE Silver.Fact_Maintenance
ADD CONSTRAINT FK_Silver_Maintenance_Type
FOREIGN KEY (MaintenanceTypeKey)
REFERENCES Silver.Dim_MaintenanceType(MaintenanceTypeKey);
GO

-- 3 Créer les 11 tables Silver Gold

CREATE TABLE Gold.Dim_Date
(
    DateKey INT NOT NULL PRIMARY KEY,
    FullDate DATE NOT NULL,
    DayNumber INT,
    MonthNumber INT,
    MonthName VARCHAR(20),
    QuarterNumber INT,
    YearNumber INT
);
GO

CREATE TABLE Gold.Dim_Equipment
(
    EquipmentKey INT IDENTITY(1,1) PRIMARY KEY,
    EquipmentID VARCHAR(50) NOT NULL,
    EquipmentName VARCHAR(100),
    EquipmentType VARCHAR(50),
    Department VARCHAR(100),
    StartDate DATE NOT NULL,
    EndDate DATE,
    IsCurrent BIT NOT NULL
);
GO

  /* FACT DRILLING */
CREATE TABLE Gold.Fact_Drilling
(
    DrillingKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    DateKey INT NOT NULL,
    EquipmentKey INT NOT NULL,
    ShiftKey INT NOT NULL,
    SiteKey INT NOT NULL,
    ActualMeters DECIMAL(18,2),
    PlanMeters DECIMAL(18,2),

    CONSTRAINT FK_Gold_Drilling_Date
        FOREIGN KEY (DateKey) REFERENCES Gold.Dim_Date(DateKey),

    CONSTRAINT FK_Gold_Drilling_Equipment
        FOREIGN KEY (EquipmentKey) REFERENCES Gold.Dim_Equipment(EquipmentKey),

    CONSTRAINT FK_Gold_Drilling_Shift
        FOREIGN KEY (ShiftKey) REFERENCES Gold.Dim_Shift(ShiftKey),

    CONSTRAINT FK_Gold_Drilling_Site
        FOREIGN KEY (SiteKey) REFERENCES Gold.Dim_Site(SiteKey)
);
GO

/* FACT BLASTING */
CREATE TABLE Gold.Fact_Blasting
(
    BlastingKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    DateKey INT NOT NULL,
    SiteKey INT NOT NULL,
    ZoneID VARCHAR(50),
    ActualTonnes DECIMAL(18,2),
    PlanTonnes DECIMAL(18,2),
    ActualHoles INT,
    PlanHoles INT,

    CONSTRAINT FK_Gold_Blasting_Date
        FOREIGN KEY (DateKey) REFERENCES Gold.Dim_Date(DateKey),

    CONSTRAINT FK_Gold_Blasting_Site
        FOREIGN KEY (SiteKey) REFERENCES Gold.Dim_Site(SiteKey)
);
GO

/* FACT HAULING */
CREATE TABLE Gold.Fact_Hauling
(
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

    CONSTRAINT FK_Gold_Hauling_Date
        FOREIGN KEY (DateKey) REFERENCES Gold.Dim_Date(DateKey),

    CONSTRAINT FK_Gold_Hauling_Equipment
        FOREIGN KEY (EquipmentKey) REFERENCES Gold.Dim_Equipment(EquipmentKey),

    CONSTRAINT FK_Gold_Hauling_Shift
        FOREIGN KEY (ShiftKey) REFERENCES Gold.Dim_Shift(ShiftKey),

    CONSTRAINT FK_Gold_Hauling_Site
        FOREIGN KEY (SiteKey) REFERENCES Gold.Dim_Site(SiteKey),

    CONSTRAINT FK_Gold_Hauling_Material
        FOREIGN KEY (MaterialKey) REFERENCES Gold.Dim_Material(MaterialKey)
);
GO

/* FACT PRODUCTION */
CREATE TABLE Gold.Fact_Production
(
    ProductionKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    DateKey INT NOT NULL,
    SiteKey INT NOT NULL,
    MaterialKey INT NOT NULL,
    ActualTonnes DECIMAL(18,2),
    PlanTonnes DECIMAL(18,2),
    CuGrade DECIMAL(10,4),
    CuContained DECIMAL(18,2),

    CONSTRAINT FK_Gold_Production_Date
        FOREIGN KEY (DateKey) REFERENCES Gold.Dim_Date(DateKey),

    CONSTRAINT FK_Gold_Production_Site
        FOREIGN KEY (SiteKey) REFERENCES Gold.Dim_Site(SiteKey),

    CONSTRAINT FK_Gold_Production_Material
        FOREIGN KEY (MaterialKey) REFERENCES Gold.Dim_Material(MaterialKey)
);
GO

/* FACT MAINTENANCE */
CREATE TABLE Gold.Fact_Maintenance
(
    MaintenanceKey BIGINT IDENTITY(1,1) PRIMARY KEY,
    EventID VARCHAR(50) NOT NULL UNIQUE,
    DateKey INT NOT NULL,
    EquipmentKey INT NOT NULL,
    MaintenanceTypeKey INT NOT NULL,
    Downtime DECIMAL(10,2),
    OperatingTime DECIMAL(10,2),

    CONSTRAINT FK_Gold_Maintenance_Date
        FOREIGN KEY (DateKey) REFERENCES Gold.Dim_Date(DateKey),

    CONSTRAINT FK_Gold_Maintenance_Equipment
        FOREIGN KEY (EquipmentKey) REFERENCES Gold.Dim_Equipment(EquipmentKey),

    CONSTRAINT FK_Gold_Maintenance_Type
        FOREIGN KEY (MaintenanceTypeKey)
        REFERENCES Gold.Dim_MaintenanceType(MaintenanceTypeKey)
);
GO

CREATE TABLE Gold.Dim_Shift
(
    ShiftKey INT IDENTITY(1,1) PRIMARY KEY,
    ShiftID INT NOT NULL,
    ShiftName VARCHAR(50)
);
GO

CREATE TABLE Gold.Dim_Site
(
    SiteKey INT IDENTITY(1,1) PRIMARY KEY,
    SiteID VARCHAR(20) NOT NULL,
    SiteName VARCHAR(100)
);
GO

CREATE TABLE Gold.Dim_Material
(
    MaterialKey INT IDENTITY(1,1) PRIMARY KEY,
    MaterialID INT NOT NULL,
    MaterialType VARCHAR(50),
    MaterialCategory VARCHAR(50)
);
GO

CREATE TABLE Gold.Dim_MaintenanceType
(
    MaintenanceTypeKey INT IDENTITY(1,1) PRIMARY KEY,
    MaintenanceType VARCHAR(100) NOT NULL
);
GO
