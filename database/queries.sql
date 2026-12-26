
USE wildlife;

-- 1. DISPLAY ALL RESCUE CENTERS
SELECT * FROM RescueCenter;

-- 2. DISPLAY ALL ANIMALS
SELECT * FROM Animal;

-- 3. DISPLAY ANIMALS WITH THEIR RESCUE CENTER
SELECT
    a.AnimalID,
    a.`Condition`,
    a.Sex,
    r.CenterName
FROM Animal a
JOIN RescueCenter r
ON a.CenterID = r.CenterID;

-- 4. DISPLAY ANIMAL TREATMENT DETAILS
SELECT
    a.AnimalID,
    a.`Condition`,
    t.Diagnosis,
    t.Medication,
    t.Outcome
FROM Animal a
JOIN Treatment t
ON a.AnimalID = t.AnimalID;

-- 5. DISPLAY RESCUE REPORTS WITH ANIMAL DETAILS
SELECT
    rr.ReportID,
    a.AnimalID,
    rr.Location,
    rr.Priority,
    rr.Description
FROM RescueReport rr
JOIN Animal a
ON rr.AnimalID = a.AnimalID;

-- 6. COUNT ANIMALS IN EACH RESCUE CENTER
SELECT
    r.CenterName,
    COUNT(a.AnimalID) AS TotalAnimals
FROM RescueCenter r
LEFT JOIN Animal a
ON r.CenterID = a.CenterID
AND NOT EXISTS (
    SELECT 1
    FROM ReleaseRecord rel
    WHERE rel.AnimalID = a.AnimalID
)
GROUP BY r.CenterID, r.CenterName;

-- 7. UPDATE ANIMAL CONDITION
UPDATE Animal
SET `Condition` = 'Under Observation'
WHERE AnimalID = 1;

-- 8. ALTER TABLE
ALTER TABLE Animal
ADD COLUMN Remarks VARCHAR(200);

-- 9. TRANSACTION EXAMPLE
START TRANSACTION;

UPDATE Animal
SET `Condition` = 'Stable'
WHERE AnimalID = 3;

COMMIT;

-- 10. ROLLBACK EXAMPLE
START TRANSACTION;

UPDATE Animal
SET `Condition` = 'Test Change'
WHERE AnimalID = 3;

ROLLBACK;

-- 11. DELETE A RESCUE REPORT
DELETE FROM RescueReport
WHERE ReportID = 4;

-- 12. DISPLAY RELEASE RECORDS
SELECT * FROM ReleaseRecord;

-- ==========================================
-- DROP COMMANDS (DDL)
-- ==========================================

-- Create a temporary table for DROP demonstration
CREATE TABLE DropPractice (
    ID INT PRIMARY KEY,
    Name VARCHAR(50)
);

-- Insert sample record
INSERT INTO DropPractice VALUES (1, 'Test Record');

-- Display the table before dropping
SELECT * FROM DropPractice;

-- Drop the temporary table
DROP TABLE DropPractice;

-- Verify that the table has been dropped
SHOW TABLES;
