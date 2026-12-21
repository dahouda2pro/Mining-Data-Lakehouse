/*
LAB-04 - REQUETES ANALYTIQUES SQL
Data Warehouse : Mining_DataWarehouse
SQL Server / T-SQL

Prerequis : les tables et donnees synthetiques du corrigé doivent deja
etre creees et chargees dans Mining_DataWarehouse.

Hypotheses :
- CycleTime est exprime en minutes.
- OperatingTime et Downtime sont exprimes en heures.
- CuGrade est exprime en pourcentage.
*/

USE Mining_DataWarehouse;
GO
SET NOCOUNT ON;
GO

/* 1. TOTAL MATERIAL MOVED (TMM) PAR JOUR */
SELECT
    d.FullDate,
    SUM(h.Tonnes) AS TMM_Tonnes
FROM dbo.Fact_Hauling AS h
JOIN dbo.Dim_Date AS d ON d.DateKey = h.DateKey
GROUP BY d.FullDate
ORDER BY d.FullDate;
GO

/* 2. TONNES DE MINERAI ET DE STERILE PAR JOUR */
SELECT
    d.FullDate,
    m.MaterialType,
    SUM(h.Tonnes) AS TotalTonnes
FROM dbo.Fact_Hauling AS h
JOIN dbo.Dim_Date AS d ON d.DateKey = h.DateKey
JOIN dbo.Dim_Material AS m ON m.MaterialKey = h.MaterialKey
GROUP BY d.FullDate, m.MaterialType
ORDER BY d.FullDate, m.MaterialType;
GO

/* 3. DRILL ACTUAL METRES VS PLAN METRES */
SELECT
    d.FullDate,
    SUM(f.ActualMeters) AS ActualMeters,
    SUM(f.PlanMeters) AS PlanMeters,
    SUM(f.ActualMeters) - SUM(f.PlanMeters) AS VarianceMeters,
    CAST(
        100.0 * SUM(f.ActualMeters) / NULLIF(SUM(f.PlanMeters), 0)
        AS DECIMAL(10, 2)
    ) AS AchievementPercent
FROM dbo.Fact_Drilling AS f
JOIN dbo.Dim_Date AS d ON d.DateKey = f.DateKey
GROUP BY d.FullDate
ORDER BY d.FullDate;
GO

/* 4. BLAST ACTUAL TONNES VS PLAN TONNES */
SELECT
    d.FullDate,
    SUM(b.ActualTonnes) AS ActualTonnes,
    SUM(b.PlanTonnes) AS PlanTonnes,
    SUM(b.ActualTonnes) - SUM(b.PlanTonnes) AS VarianceTonnes,
    CAST(
        100.0 * SUM(b.ActualTonnes) / NULLIF(SUM(b.PlanTonnes), 0)
        AS DECIMAL(10, 2)
    ) AS AchievementPercent
FROM dbo.Fact_Blasting AS b
JOIN dbo.Dim_Date AS d ON d.DateKey = b.DateKey
GROUP BY d.FullDate
ORDER BY d.FullDate;
GO

/* 5. TRUCK PRODUCTIVITY PAR EQUIPEMENT
   CycleTime en minutes ; resultat en tonnes/heure. */
SELECT
    e.EquipmentID,
    e.EquipmentName,
    SUM(h.Tonnes) AS TotalTonnes,
    SUM(h.CycleTime) AS TotalCycleTime_Minutes,
    CAST(
        SUM(h.Tonnes) * 60.0 / NULLIF(SUM(h.CycleTime), 0)
        AS DECIMAL(12, 2)
    ) AS Productivity_TonnesPerHour
FROM dbo.Fact_Hauling AS h
JOIN dbo.Dim_Equipment AS e ON e.EquipmentKey = h.EquipmentKey
WHERE e.EquipmentType = 'Truck'
GROUP BY e.EquipmentID, e.EquipmentName
ORDER BY Productivity_TonnesPerHour DESC;
GO

/* 6. AVERAGE CYCLE TIME PAR SHIFT */
SELECT
    s.ShiftID,
    s.ShiftName,
    AVG(CAST(h.CycleTime AS DECIMAL(18, 4))) AS AverageCycleTime_Minutes,
    COUNT_BIG(*) AS NumberOfCycles
FROM dbo.Fact_Hauling AS h
JOIN dbo.Dim_Shift AS s ON s.ShiftKey = h.ShiftKey
GROUP BY s.ShiftID, s.ShiftName
ORDER BY s.ShiftID;
GO

/* 7. EQUIPMENT AVAILABILITY
   OperatingTime / (OperatingTime + Downtime) * 100.
   Les deux durées doivent couvrir la meme periode et ne pas se chevaucher. */
SELECT
    e.EquipmentID,
    e.EquipmentName,
    SUM(m.OperatingTime) AS OperatingTime_Hours,
    SUM(m.Downtime) AS Downtime_Hours,
    CAST(
        100.0 * SUM(m.OperatingTime)
        / NULLIF(SUM(m.OperatingTime) + SUM(m.Downtime), 0)
        AS DECIMAL(10, 2)
    ) AS AvailabilityPercent
FROM dbo.Fact_Maintenance AS m
JOIN dbo.Dim_Equipment AS e ON e.EquipmentKey = m.EquipmentKey
GROUP BY e.EquipmentID, e.EquipmentName
ORDER BY AvailabilityPercent DESC;
GO

/* 8. COPPER CONTAINED PAR MOIS
   CuContained = ActualTonnes * CuGrade / 100.
   On filtre Ore pour exclure le Waste. */
SELECT
    d.YearNumber,
    d.MonthNumber,
    d.MonthName,
    CAST(
        SUM(p.ActualTonnes * p.CuGrade / 100.0)
        AS DECIMAL(18, 2)
    ) AS CopperContained_Tonnes
FROM dbo.Fact_Production AS p
JOIN dbo.Dim_Date AS d ON d.DateKey = p.DateKey
JOIN dbo.Dim_Material AS m ON m.MaterialKey = p.MaterialKey
WHERE m.MaterialType = 'Ore'
GROUP BY d.YearNumber, d.MonthNumber, d.MonthName
ORDER BY d.YearNumber, d.MonthNumber;
GO
