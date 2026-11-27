-- PART 3: CREATE TABLES
USE CommunityClinic;

-- Part 4: Added primary keys, foreign keys,
-- NOT NULL constraints, and AUTO_INCREMENT.
--
-- Remaining Part 4: Review and add UNIQUE
-- and CHECK constraints where appropriate.

-- TABLE 1: PATIENT
CREATE TABLE PATIENT (
    PatientID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Email VARCHAR(100),
    Phone VARCHAR(20)
);

-- TABLE 2: PROVIDER
CREATE TABLE PROVIDER (
    ProviderID INT AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    Specialty VARCHAR(100) NOT NULL,
    Email VARCHAR(100),
    Phone VARCHAR(20)
);

-- TABLE 3: CLINIC_ROOM
CREATE TABLE CLINIC_ROOM (
    RoomID INT AUTO_INCREMENT PRIMARY KEY,
    RoomName VARCHAR(50) NOT NULL,
    Floor INT NOT NULL,
    RoomType VARCHAR(50) NOT NULL
);

-- TABLE 4: SERVICE
CREATE TABLE SERVICE (
    ServiceID INT AUTO_INCREMENT PRIMARY KEY,
    ServiceName VARCHAR(100) NOT NULL,
    Description TEXT,
    DefaultDurationMinutes INT NOT NULL,
    StandardFee DECIMAL(10,2) NOT NULL
);

-- TABLE 5: APPOINTMENT
CREATE TABLE APPOINTMENT (
    AppointmentID INT AUTO_INCREMENT PRIMARY KEY,
    PatientID INT NOT NULL,
    ProviderID INT NOT NULL,
    RoomID INT NOT NULL,
    AppointmentDate DATE NOT NULL,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,
    Status VARCHAR(30) NOT NULL DEFAULT 'Scheduled',
    Notes TEXT,

    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (PatientID)
        REFERENCES PATIENT(PatientID),

    CONSTRAINT fk_appointment_provider
        FOREIGN KEY (ProviderID)
        REFERENCES PROVIDER(ProviderID),

    CONSTRAINT fk_appointment_room
        FOREIGN KEY (RoomID)
        REFERENCES CLINIC_ROOM(RoomID)
);

-- TABLE 6: APPOINTMENT_SERVICE
CREATE TABLE APPOINTMENT_SERVICE (
    AppointmentID INT NOT NULL,
    ServiceID INT NOT NULL,
    PriceCharged DECIMAL(10,2) NOT NULL,
    ActualDurationMinutes INT,

    PRIMARY KEY (AppointmentID, ServiceID),

    CONSTRAINT fk_as_appointment
        FOREIGN KEY (AppointmentID)
        REFERENCES APPOINTMENT(AppointmentID),

    CONSTRAINT fk_as_service
        FOREIGN KEY (ServiceID)
        REFERENCES SERVICE(ServiceID)
);

-- TABLE 7: PROVIDER_SERVICE
CREATE TABLE PROVIDER_SERVICE (
    ProviderID INT NOT NULL,
    ServiceID INT NOT NULL,
    CustomRate DECIMAL(10,2),

    PRIMARY KEY (ProviderID, ServiceID),

    CONSTRAINT fk_ps_provider
        FOREIGN KEY (ProviderID)
        REFERENCES PROVIDER(ProviderID),

    CONSTRAINT fk_ps_service
        FOREIGN KEY (ServiceID)
        REFERENCES SERVICE(ServiceID)
);

-- TABLE 8: PROVIDER_AVAILABILITY
CREATE TABLE PROVIDER_AVAILABILITY (
    AvailabilityID INT AUTO_INCREMENT PRIMARY KEY,
    ProviderID INT NOT NULL,
    DayOfWeek VARCHAR(15) NOT NULL,
    StartTime TIME NOT NULL,
    EndTime TIME NOT NULL,

    CONSTRAINT fk_availability_provider
        FOREIGN KEY (ProviderID)
        REFERENCES PROVIDER(ProviderID)
);