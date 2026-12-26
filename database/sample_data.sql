
USE wildlife;

-- INSERT RESCUE CENTERS
INSERT INTO RescueCenter
(CenterID, CenterName, Address, Capacity)
VALUES
(1, 'Green Haven', 'North Road', 10),
(2, 'Forest Care', 'Lake Road', 5),
(3, 'Happy Paws', 'Hill Street', 1);

-- INSERT ANIMALS
INSERT INTO Animal
(AnimalID, CenterID, RescueDate, Sex, EstimatedAge, `Condition`)
VALUES
(1, 1, '2026-11-01', 'M', 2, 'Injured'),
(2, 1, '2026-11-03', 'F', 1.5, 'Recovered'),
(3, 2, '2026-11-05', 'U', 0.5, 'Weak'),
(4, 2, '2026-11-07', 'F', 4, 'Recovered'),
(5, 3, '2026-11-09', 'M', 3, 'Injured'),
(6, 1, '2026-11-11', 'U', NULL, 'Stable');

-- INSERT RESCUE REPORTS
INSERT INTO RescueReport
(ReportID, AnimalID, ReportDate, Location, Description, Priority)
VALUES
(1, 1, '2026-11-01', 'Highway', 'Leg injury', 'High'),
(2, 3, '2026-11-05', 'Village', 'Found alone', 'Medium'),
(3, 5, '2026-11-09', 'Farm', 'Wing injury', 'High'),
(4, 6, '2026-11-11', 'Park', NULL, 'Low');

-- INSERT TREATMENTS
INSERT INTO Treatment
(TreatmentID, AnimalID, TreatmentDate, Diagnosis, Medication, Outcome)
VALUES
(1, 1, '2026-11-02', 'Fracture', 'Painkiller', 'Improving'),
(2, 2, '2026-11-04', 'Wound', 'Antiseptic', 'Healed'),
(3, 3, '2026-11-06', 'Dehydration', 'Fluids', 'Improving'),
(4, 5, '2026-11-10', 'Sprain', NULL, NULL);

-- INSERT RELEASE RECORDS
INSERT INTO ReleaseRecord
(ReleaseID, AnimalID, CenterID, ReleaseDate, ReleaseLocation, ReleaseCondition)
VALUES
(1, 2, 1, '2026-12-01', 'Reserve forest', 'Healthy'),
(2, 4, 2, '2026-12-05', 'Wetland', 'Healthy');

COMMIT;
