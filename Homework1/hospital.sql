
DROP TABLE IF EXISTS Procedures;
DROP TABLE IF EXISTS TreatmentSessions;
DROP TABLE IF EXISTS DepartmentPersonnel;
DROP TABLE IF EXISTS Diagnoses;
DROP TABLE IF EXISTS Departments;
DROP TABLE IF EXISTS Wards;
DROP TABLE IF EXISTS Doctors;
DROP TABLE IF EXISTS Patients;

CREATE TABLE Patients (
    id              SERIAL          PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    
    CONSTRAINT chk_patient_name_not_empty CHECK (LENGTH(TRIM(name)) > 0)
);

CREATE TABLE Doctors (
    id              SERIAL          PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    
    CONSTRAINT chk_doctor_name_not_empty CHECK (LENGTH(TRIM(name)) > 0)
);

CREATE TABLE Wards (
    id              SERIAL          PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    location        VARCHAR(200)    NOT NULL,
    
    CONSTRAINT chk_ward_name_not_empty CHECK (LENGTH(TRIM(name)) > 0),
    CONSTRAINT chk_ward_location_not_empty CHECK (LENGTH(TRIM(location)) > 0)
);
CREATE TABLE Departments (
    id              SERIAL          PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL UNIQUE,
    
    CONSTRAINT chk_dept_name_not_empty CHECK (LENGTH(TRIM(name)) > 0)
);

CREATE TABLE Diagnoses (
    id              SERIAL          PRIMARY KEY,
    name            VARCHAR(200)    NOT NULL,
    
    CONSTRAINT chk_diagnosis_name_not_empty CHECK (LENGTH(TRIM(name)) > 0)
);

CREATE TABLE DepartmentPersonnel (
    departmentId    INTEGER         NOT NULL,
    wardId          INTEGER         NOT NULL,
    doctorId        INTEGER         NOT NULL,
    
    PRIMARY KEY (doctorId, wardId, departmentId),
    
    CONSTRAINT fk_deptpers_department 
        FOREIGN KEY (departmentId) REFERENCES Departments(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_deptpers_ward 
        FOREIGN KEY (wardId) REFERENCES Wards(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_deptpers_doctor 
        FOREIGN KEY (doctorId) REFERENCES Doctors(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE TreatmentSessions (
    treatmentId     SERIAL          PRIMARY KEY,
    patientId       INTEGER         NOT NULL,
    doctorId        INTEGER         NOT NULL,
    diagnosisId     INTEGER         NOT NULL,
    wardId          INTEGER         NOT NULL,
    admissionDate   DATE            NOT NULL,
    dischargeDate   DATE            DEFAULT NULL,
    prescription    TEXT            DEFAULT NULL,
    
    CONSTRAINT fk_treatment_patient 
        FOREIGN KEY (patientId) REFERENCES Patients(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_treatment_doctor 
        FOREIGN KEY (doctorId) REFERENCES Doctors(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_treatment_diagnosis 
        FOREIGN KEY (diagnosisId) REFERENCES Diagnoses(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_treatment_ward 
        FOREIGN KEY (wardId) REFERENCES Wards(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT chk_discharge_after_admission 
        CHECK (dischargeDate IS NULL OR dischargeDate >= admissionDate)
);

CREATE TABLE Procedures (
    procedureId     SERIAL          PRIMARY KEY,
    treatmentId     INTEGER         NOT NULL,
    doctorId        INTEGER         NOT NULL,
    name            VARCHAR(200)    NOT NULL,
    cost            DECIMAL(10, 2)  NOT NULL DEFAULT 0.00,
    date            DATE            NOT NULL,
    
    CONSTRAINT fk_procedure_treatment 
        FOREIGN KEY (treatmentId) REFERENCES TreatmentSessions(treatmentId)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_procedure_doctor 
        FOREIGN KEY (doctorId) REFERENCES Doctors(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    
    CONSTRAINT chk_procedure_name_not_empty CHECK (LENGTH(TRIM(name)) > 0),
    CONSTRAINT chk_procedure_cost_positive CHECK (cost >= 0)
);

select * from procedures