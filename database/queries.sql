-- Demo queries. Data changes are rolled back.
USE wildlife;
-- JOIN
SELECT a.AnimalID, a.`Condition`, c.CenterName, t.Diagnosis
FROM Animal a
JOIN RescueCenter c ON c.CenterID = a.CenterID
JOIN Treatment t ON t.AnimalID = a.AnimalID;
-- GROUP BY
SELECT c.CenterName, COUNT(a.AnimalID) AS Animals
FROM RescueCenter c LEFT JOIN Animal a ON a.CenterID = c.CenterID
GROUP BY c.CenterID, c.CenterName;
-- Subquery: not yet released
SELECT * FROM Animal WHERE AnimalID NOT IN (SELECT AnimalID FROM ReleaseRecord);

START TRANSACTION;
INSERT INTO RescueCenter (CenterName, Address, Capacity) VALUES ('Demo', 'Demo Road', 2);
UPDATE Animal SET `Condition` = 'Stable' WHERE AnimalID = 3;
DELETE FROM RescueReport WHERE ReportID = 4;
ROLLBACK;

-- DDL on a practice table
CREATE TABLE Practice (ID INT PRIMARY KEY);
ALTER TABLE Practice ADD Name VARCHAR(50);
TRUNCATE TABLE Practice;
DROP TABLE Practice;
