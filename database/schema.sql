
CREATE DATABASE IF NOT EXISTS wildlife;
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
    CenterID INT NOT NULL,
    RescueDate DATE NOT NULL,
    Sex CHAR(1) NOT NULL CHECK (Sex IN ('M', 'F', 'U')),
    EstimatedAge DECIMAL(4,1) CHECK (EstimatedAge >= 0),
    `Condition` VARCHAR(100) NOT NULL,
    FOREIGN KEY (CenterID) REFERENCES RescueCenter(CenterID)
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
    FOREIGN KEY (AnimalID) REFERENCES Animal(AnimalID)
);

-- 4. TREATMENT
CREATE TABLE Treatment (
    TreatmentID INT AUTO_INCREMENT PRIMARY KEY,
    AnimalID INT NOT NULL,
    TreatmentDate DATE NOT NULL,
    Diagnosis VARCHAR(200) NOT NULL,
    Medication VARCHAR(200),
    Outcome VARCHAR(200),
    FOREIGN KEY (AnimalID) REFERENCES Animal(AnimalID)
);

-- 5. RELEASE RECORD
CREATE TABLE ReleaseRecord (
    ReleaseID INT AUTO_INCREMENT PRIMARY KEY,
    AnimalID INT NOT NULL UNIQUE,
    CenterID INT NOT NULL,
    ReleaseDate DATE NOT NULL,
    ReleaseLocation VARCHAR(200) NOT NULL,
    ReleaseCondition VARCHAR(100) NOT NULL,
    FOREIGN KEY (AnimalID) REFERENCES Animal(AnimalID),
    FOREIGN KEY (CenterID) REFERENCES RescueCenter(CenterID)
);

-- TRIGGER 1: PREVENT OVERFILLING A RESCUE CENTER
DELIMITER //

CREATE TRIGGER trg_capacity_insert
BEFORE INSERT ON Animal
FOR EACH ROW
BEGIN
    DECLARE v_capacity INT;
    DECLARE v_count INT;

    SELECT Capacity INTO v_capacity
    FROM RescueCenter
    WHERE CenterID = NEW.CenterID
    FOR UPDATE;

    IF v_capacity IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Rescue center does not exist';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM Animal a
    WHERE a.CenterID = NEW.CenterID
    AND NOT EXISTS (
        SELECT 1
        FROM ReleaseRecord r
        WHERE r.AnimalID = a.AnimalID
    );

    IF v_count >= v_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Rescue centre is full';
    END IF;
END//

-- TRIGGER 2: CHECK CAPACITY WHEN AN ANIMAL CHANGES CENTER
CREATE TRIGGER trg_capacity_update
BEFORE UPDATE ON Animal
FOR EACH ROW
BEGIN
    DECLARE v_capacity INT;
    DECLARE v_count INT;

    IF NEW.CenterID <> OLD.CenterID THEN

        SELECT Capacity INTO v_capacity
        FROM RescueCenter
        WHERE CenterID = NEW.CenterID
        FOR UPDATE;

        IF v_capacity IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Rescue center does not exist';
        END IF;

        SELECT COUNT(*) INTO v_count
        FROM Animal a
        WHERE a.CenterID = NEW.CenterID
        AND NOT EXISTS (
            SELECT 1
            FROM ReleaseRecord r
            WHERE r.AnimalID = a.AnimalID
        );

        IF v_count >= v_capacity THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Rescue centre is full';
        END IF;

    END IF;
END//

DELIMITER ;
-- TRIGGER 3: PREVENT INVALID RELEASE DATE
DELIMITER //

CREATE TRIGGER trg_release_date_check
BEFORE INSERT ON ReleaseRecord
FOR EACH ROW
BEGIN
    DECLARE v_rescue_date DATE;

    SELECT RescueDate
    INTO v_rescue_date
    FROM Animal
    WHERE AnimalID = NEW.AnimalID;

    IF NEW.ReleaseDate < v_rescue_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Release date cannot be earlier than rescue date';
    END IF;
END//

-- TRIGGER 4: CHECK RELEASE DATE WHEN RECORD IS UPDATED
CREATE TRIGGER trg_release_date_update
BEFORE UPDATE ON ReleaseRecord
FOR EACH ROW
BEGIN
    DECLARE v_rescue_date DATE;

    SELECT RescueDate
    INTO v_rescue_date
    FROM Animal
    WHERE AnimalID = NEW.AnimalID;

    IF NEW.ReleaseDate < v_rescue_date THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Release date cannot be earlier than rescue date';
    END IF;
END//

DELIMITER ;
