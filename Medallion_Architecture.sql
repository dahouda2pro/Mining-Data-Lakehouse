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
