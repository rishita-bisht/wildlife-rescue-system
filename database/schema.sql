-- WARNING: erases and rebuilds the wildlife database. Run as root.
DROP DATABASE IF EXISTS wildlife;
CREATE DATABASE wildlife;
USE wildlife;

-- 1. RESCUE CENTER
CREATE TABLE RescueCenter (
    CenterID INT AUTO_INCREMENT PRIMARY KEY,
    CenterName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Capacity INT NOT NULL CHECK (Capacity > 0)
);

-- 2. ANIMAL
CREATE TABLE Animal (
    AnimalID INT AUTO_INCREMENT PRIMARY KEY,
    CenterID INT,
    RescueDate DATE NOT NULL,
    Sex CHAR(1) NOT NULL CHECK (Sex IN ('M', 'F', 'U')),
    EstimatedAge DECIMAL(4,1) CHECK (EstimatedAge >= 0),
    `Condition` VARCHAR(100) NOT NULL,
    FOREIGN KEY (CenterID) REFERENCES RescueCenter(CenterID) ON DELETE SET NULL
);

-- 3. RESCUE REPORT
CREATE TABLE RescueReport (
    ReportID INT AUTO_INCREMENT PRIMARY KEY,
    AnimalID INT NOT NULL,
    ReportDate DATE NOT NULL,
    Location VARCHAR(200) NOT NULL,
    Description VARCHAR(500),
    Priority VARCHAR(10) NOT NULL
        CHECK (Priority IN ('Low', 'Medium', 'High')),
    FOREIGN KEY (AnimalID) REFERENCES Animal(AnimalID) ON DELETE CASCADE
);

-- 4. TREATMENT
CREATE TABLE Treatment (
    TreatmentID INT AUTO_INCREMENT PRIMARY KEY,
    AnimalID INT NOT NULL,
    TreatmentDate DATE NOT NULL,
    Diagnosis VARCHAR(200) NOT NULL,
    Medication VARCHAR(200),
    Outcome VARCHAR(200),
    FOREIGN KEY (AnimalID) REFERENCES Animal(AnimalID) ON DELETE CASCADE
);

-- 5. RELEASE RECORD
CREATE TABLE ReleaseRecord (
    ReleaseID INT AUTO_INCREMENT PRIMARY KEY,
    AnimalID INT NOT NULL UNIQUE,
    CenterID INT,
    ReleaseDate DATE NOT NULL,
    ReleaseLocation VARCHAR(200) NOT NULL,
    ReleaseCondition VARCHAR(100) NOT NULL,
    FOREIGN KEY (AnimalID) REFERENCES Animal(AnimalID) ON DELETE CASCADE,
    FOREIGN KEY (CenterID) REFERENCES RescueCenter(CenterID) ON DELETE SET NULL
);

DELIMITER //

-- No new animal in a full centre
CREATE TRIGGER trg_animal_insert BEFORE INSERT ON Animal
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Animal WHERE CenterID = NEW.CenterID AND AnimalID NOT IN (SELECT AnimalID FROM ReleaseRecord)) >= (SELECT Capacity FROM RescueCenter WHERE CenterID = NEW.CenterID) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rescue centre is full';
    END IF;
END//

-- No moving an animal into a full centre
CREATE TRIGGER trg_animal_update BEFORE UPDATE ON Animal
FOR EACH ROW
BEGIN
    IF NOT (NEW.CenterID <=> OLD.CenterID)
       AND NEW.AnimalID NOT IN (SELECT AnimalID FROM ReleaseRecord)
       AND (SELECT COUNT(*) FROM Animal WHERE CenterID = NEW.CenterID AND AnimalID NOT IN (SELECT AnimalID FROM ReleaseRecord)) >= (SELECT Capacity FROM RescueCenter WHERE CenterID = NEW.CenterID) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rescue centre is full';
    END IF;
END//

-- Capacity cannot drop below the animals staying
CREATE TRIGGER trg_center_update BEFORE UPDATE ON RescueCenter
FOR EACH ROW
BEGIN
    IF NEW.Capacity < (SELECT COUNT(*) FROM Animal WHERE CenterID = OLD.CenterID AND AnimalID NOT IN (SELECT AnimalID FROM ReleaseRecord)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Capacity is less than the animals staying';
    END IF;
END//

-- A centre with animals cannot be deleted
CREATE TRIGGER trg_center_delete BEFORE DELETE ON RescueCenter
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Animal WHERE CenterID = OLD.CenterID AND AnimalID NOT IN (SELECT AnimalID FROM ReleaseRecord)) > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unreleased animals are still in this centre';
    END IF;
END//

-- Undoing a release needs a free place
CREATE TRIGGER trg_release_delete BEFORE DELETE ON ReleaseRecord
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Animal WHERE CenterID = OLD.CenterID AND AnimalID NOT IN (SELECT AnimalID FROM ReleaseRecord)) >= (SELECT Capacity FROM RescueCenter WHERE CenterID = OLD.CenterID) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rescue centre is full';
    END IF;
END//

-- Automatically copy the animal's centre into the release record
CREATE TRIGGER trg_release_insert BEFORE INSERT ON ReleaseRecord
FOR EACH ROW
BEGIN
    SET NEW.CenterID = (SELECT CenterID FROM Animal WHERE AnimalID = NEW.AnimalID);
END//

DELIMITER ;
