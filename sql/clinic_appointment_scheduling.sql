
-- Clinic Appointment Scheduling System
-- COMP 440
-- Phase 3

-- 1. DATABASE SETUP

DROP DATABASE IF EXISTS CommunityClinic;

CREATE DATABASE CommunityClinic;

USE CommunityClinic;

-- 2. TABLE CREATION

USE CommunityClinic;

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

-- 3. CONSTRAINTS

ALTER TABLE PATIENT
    ADD CONSTRAINT uq_patient_email UNIQUE (Email);

ALTER TABLE PROVIDER
    ADD CONSTRAINT uq_provider_email UNIQUE (Email);

ALTER TABLE CLINIC_ROOM
    ADD CONSTRAINT uq_clinic_room_name UNIQUE (RoomName);

ALTER TABLE SERVICE
    ADD CONSTRAINT uq_service_name UNIQUE (ServiceName);

ALTER TABLE SERVICE
    ADD CONSTRAINT chk_service_duration CHECK (DefaultDurationMinutes > 0),
    ADD CONSTRAINT chk_service_fee CHECK (StandardFee >= 0.00);

ALTER TABLE APPOINTMENT
    ADD CONSTRAINT chk_appointment_times CHECK (EndTime > StartTime),
    ADD CONSTRAINT chk_appointment_status CHECK (Status IN ('Scheduled', 'Completed', 'Canceled', 'No-Show'));

ALTER TABLE APPOINTMENT_SERVICE
    ADD CONSTRAINT chk_as_price CHECK (PriceCharged >= 0.00),
    ADD CONSTRAINT chk_as_duration CHECK (ActualDurationMinutes IS NULL OR ActualDurationMinutes > 0);

ALTER TABLE PROVIDER_SERVICE
    ADD CONSTRAINT chk_ps_custom_rate CHECK (CustomRate IS NULL OR CustomRate >= 0.00);

ALTER TABLE PROVIDER_AVAILABILITY
    ADD CONSTRAINT chk_availability_day CHECK (DayOfWeek IN ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday')),
    ADD CONSTRAINT chk_availability_times CHECK (EndTime > StartTime);

-- 4. INDEXES 

-- Index 1
CREATE INDEX idx_provider_date
ON APPOINTMENT (ProviderID, AppointmentDate);

-- Index 2
CREATE INDEX idx_room_date_time
ON APPOINTMENT (RoomID, AppointmentDate, StartTime);

-- 6. SAMPLE DATA

INSERT INTO PATIENT (FirstName, LastName, DateOfBirth, Email, Phone) VALUES
    ('Elena', 'Rostova', '1991-04-12', 'elena.rostova@example.com', '818-555-0101'),
    ('Marcus', 'Chen', '1985-09-23', 'marcus.chen@example.com', '818-555-0102'),
    ('Priya', 'Patel', '1998-01-17', 'priya.patel@example.com', '818-555-0103'),
    ('David', 'Miller', '1974-11-05', 'david.miller@example.com', '818-555-0104'),
    ('Sofia', 'Alvarez', '2001-07-30', 'sofia.alvarez@example.com', '818-555-0105'),
    ('Liam', 'OConnor', '1989-03-14', NULL, '818-555-0106');

INSERT INTO PROVIDER (FirstName, LastName, Specialty, Email, Phone) VALUES
    ('Sarah', 'Lin', 'Family Medicine', 'slin@communityclinic.org', '818-555-0201'),
    ('James', 'Carter', 'Internal Medicine', 'jcarter@communityclinic.org', '818-555-0202'),
    ('Amara', 'Okafor', 'Dermatology', 'aokafor@communityclinic.org', '818-555-0203'),
    ('Hannah', 'Kim', 'Pediatrics & Urgent Care', 'hkim@communityclinic.org', '818-555-0204'),
    ('Robert', 'Hayes', 'Orthopedics', 'rhayes@communityclinic.org', '818-555-0205');

INSERT INTO CLINIC_ROOM (RoomName, Floor, RoomType) VALUES
    ('Exam 101', 1, 'Standard Exam'),
    ('Exam 102', 1, 'Standard Exam'),
    ('Procedure 201', 2, 'Procedure'),
    ('Consult 202', 2, 'Consultation'),
    ('Specialty 301', 3, 'Specialty Exam');

INSERT INTO SERVICE (ServiceName, Description, DefaultDurationMinutes, StandardFee) VALUES
    ('General Consultation', 'Routine medical evaluation and symptom review', 30, 120.00),
    ('Annual Physical Exam', 'Comprehensive preventive health checkup', 45, 200.00),
    ('Follow-Up Visit', 'Progress check for ongoing care or lab review', 20, 85.00),
    ('Skin Lesion Screening', 'Targeted dermatological skin examination', 25, 150.00),
    ('Joint Mobility Assessment', 'Musculoskeletal evaluation and treatment plan', 40, 175.00),
    ('Point-of-Care Lab Panel', 'Rapid diagnostic blood or swab testing', 15, 75.00);

INSERT INTO PROVIDER_SERVICE (ProviderID, ServiceID, CustomRate) VALUES
    (1, 1, 120.00),
    (1, 2, 200.00),
    (1, 3, 85.00),
    (1, 6, 75.00),
    (2, 1, 130.00),
    (2, 2, 210.00),
    (2, 6, 75.00),
    (3, 1, 125.00),
    (3, 4, 150.00),
    (4, 1, 115.00),
    (4, 3, 80.00),
    (4, 6, 70.00),
    (5, 1, 135.00),
    (5, 5, 180.00);

INSERT INTO PROVIDER_AVAILABILITY (ProviderID, DayOfWeek, StartTime, EndTime) VALUES
    (1, 'Monday', '08:30:00', '16:30:00'),
    (1, 'Wednesday', '08:30:00', '16:30:00'),
    (2, 'Tuesday', '09:00:00', '17:00:00'),
    (2, 'Thursday', '09:00:00', '17:00:00'),
    (3, 'Monday', '10:00:00', '18:00:00'),
    (3, 'Friday', '09:00:00', '15:00:00'),
    (4, 'Tuesday', '08:00:00', '16:00:00'),
    (5, 'Wednesday', '09:30:00', '17:30:00');

INSERT INTO APPOINTMENT (PatientID, ProviderID, RoomID, AppointmentDate, StartTime, EndTime, Status, Notes) VALUES
    (1, 1, 1, '2026-12-07', '09:00:00', '09:45:00', 'Completed', 'Annual physical and routine blood panel'),
    (2, 2, 2, '2026-12-08', '10:00:00', '10:45:00', 'Scheduled', 'General consultation plus diagnostic lab panel'),
    (3, 3, 3, '2026-12-07', '11:00:00', '11:25:00', 'Completed', 'Skin screening on left forearm'),
    (4, 1, 1, '2026-12-09', '13:00:00', '13:20:00', 'Canceled', 'Patient called ahead to cancel'),
    (5, 4, 4, '2026-12-08', '14:00:00', '14:30:00', 'Scheduled', 'Initial consultation'),
    (6, 5, 5, '2026-12-09', '10:30:00', '11:10:00', 'Completed', 'Right knee mobility evaluation'),
    (1, 3, 3, '2026-12-11', '10:30:00', '10:55:00', 'Scheduled', 'Follow-up dermatology check'),
    (2, 1, 2, '2026-12-07', '14:00:00', '14:20:00', 'Completed', 'Follow-up blood pressure review');

INSERT INTO APPOINTMENT_SERVICE (AppointmentID, ServiceID, PriceCharged, ActualDurationMinutes) VALUES
    (1, 2, 200.00, 35),
    (1, 6, 75.00, 10),
    (2, 1, 130.00, 30),
    (2, 6, 75.00, 15),
    (3, 4, 150.00, 25),
    (4, 3, 0.00, NULL),
    (5, 1, 115.00, 30),
    (6, 5, 180.00, 40),
    (7, 4, 150.00, 25),
    (8, 3, 85.00, 20);
    
-- 7. DEMONSTRATION QUERIES

-- Query 1
SELECT
    A.AppointmentID,
    P.FirstName AS PatientFirstName,
    P.LastName AS PatientLastName,
    PR.FirstName AS ProviderFirstName,
    PR.LastName AS ProviderLastName,
    A.AppointmentDate,
    A.StartTime,
    A.Status
FROM APPOINTMENT A
JOIN PATIENT P
    ON A.PatientID = P.PatientID
JOIN PROVIDER PR
    ON A.ProviderID = PR.ProviderID
ORDER BY A.AppointmentDate, A.StartTime;

-- Query 2
SELECT
    A.AppointmentID,
    S.ServiceName,
    APS.PriceCharged,
    APS.ActualDurationMinutes
FROM APPOINTMENT_SERVICE APS
JOIN APPOINTMENT A
    ON APS.AppointmentID = A.AppointmentID
JOIN SERVICE S
    ON APS.ServiceID = S.ServiceID
ORDER BY A.AppointmentID;

-- Query 3
SELECT
    P.ProviderID,
    P.FirstName,
    P.LastName,
    COUNT(A.AppointmentID) AS TotalAppointments
FROM PROVIDER P
JOIN APPOINTMENT A
    ON P.ProviderID = A.ProviderID
GROUP BY P.ProviderID, P.FirstName, P.LastName
ORDER BY TotalAppointments DESC;

-- Query 4
SELECT
    S.ServiceName,
    SUM(APS.PriceCharged) AS TotalRevenue
FROM APPOINTMENT_SERVICE APS
JOIN SERVICE S
    ON APS.ServiceID = S.ServiceID
GROUP BY S.ServiceName
ORDER BY TotalRevenue DESC;

-- Query 5
SELECT
    P.ProviderID,
    P.FirstName,
    P.LastName,
    COUNT(PS.ServiceID) AS ServicesOffered
FROM PROVIDER P
JOIN PROVIDER_SERVICE PS
    ON P.ProviderID = PS.ProviderID
GROUP BY
    P.ProviderID,
    P.FirstName,
    P.LastName
HAVING COUNT(PS.ServiceID) >
(
    SELECT AVG(ServiceCount)
    FROM
    (
        SELECT COUNT(ServiceID) AS ServiceCount
        FROM PROVIDER_SERVICE
        GROUP BY ProviderID
    ) AS ProviderCounts
);

-- Query 6
SELECT
    A.AppointmentID,
    A.AppointmentDate,
    A.Status,
    APS.ActualDurationMinutes
FROM APPOINTMENT A
JOIN APPOINTMENT_SERVICE APS
    ON A.AppointmentID = APS.AppointmentID
WHERE A.Status = 'Completed'
    AND A.AppointmentDate BETWEEN '2026-12-01' AND '2026-12-31'
    AND APS.ActualDurationMinutes > 20;

-- Query 7
SELECT
    S.ServiceName,
    P.FirstName,
    P.LastName,
    P.Specialty,
    PS.CustomRate
FROM PROVIDER_SERVICE PS
JOIN PROVIDER P
    ON PS.ProviderID = P.ProviderID
JOIN SERVICE S
    ON PS.ServiceID = S.ServiceID
ORDER BY S.ServiceName, P.LastName;

-- Query 8
SELECT
    CR.RoomID,
    CR.RoomName,
    COUNT(A.AppointmentID) AS TotalAppointments
FROM CLINIC_ROOM CR
LEFT JOIN APPOINTMENT A
    ON CR.RoomID = A.RoomID
GROUP BY
    CR.RoomID,
    CR.RoomName
ORDER BY TotalAppointments DESC;

-- 9. TRANSACTION EXAMPLE

START TRANSACTION;

INSERT INTO APPOINTMENT
(
    PatientID,
    ProviderID,
    RoomID,
    AppointmentDate,
    StartTime,
    EndTime,
    Status
)
VALUES
(
    2,
    1,
    1,
    '2026-12-16',
    '10:00:00',
    '10:45:00',
    'Scheduled'
);

INSERT INTO APPOINTMENT_SERVICE
(
    AppointmentID,
    ServiceID,
    PriceCharged,
    ActualDurationMinutes
)
VALUES
(
    LAST_INSERT_ID(),
    2,
    200.00,
    NULL
);

COMMIT;

-- 10. Advanced / Modern SQL or Database Feature

CREATE OR REPLACE VIEW vw_UpcomingScheduledAppointments AS
SELECT
    A.AppointmentID,
    A.AppointmentDate,
    A.StartTime,
    A.EndTime,
    A.Status,
    CONCAT(P.FirstName, ' ', P.LastName) AS PatientName,
    CONCAT(PR.FirstName, ' ', PR.LastName) AS ProviderName,
    PR.Specialty,
    R.RoomName,
    A.Notes
FROM APPOINTMENT A
JOIN PATIENT P
    ON A.PatientID = P.PatientID
JOIN PROVIDER PR
    ON A.ProviderID = PR.ProviderID
JOIN CLINIC_ROOM R
    ON A.RoomID = R.RoomID
WHERE A.Status = 'Scheduled';
