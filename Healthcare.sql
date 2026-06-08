CREATE DATABASE HealthCare;

USE HealthCare;

SELECT *
FROM healthcare;

SELECT DISTINCT Gender
FROM healthcare;

SELECT DISTINCT Blood_Type
FROM healthcare;

SELECT Doctor,COUNT(*) AS cnt
FROM healthcare
GROUP BY Doctor
ORDER BY cnt DESC;

SELECT Medical_Condition,COUNT(*) AS mc_count
FROM healthcare
GROUP BY Medical_Condition;

SELECT Hospital,COUNT(*) AS cnt
FROM healthcare
GROUP BY Hospital
ORDER BY cnt DESC;

SELECT Insurance_Provider,COUNT(*) AS cnt
FROM healthcare
GROUP BY Insurance_Provider
ORDER BY cnt DESC;

SELECT Admission_Type,COUNT(*) AS cnt
FROM healthcare
GROUP BY Admission_Type
ORDER BY cnt DESC;

SELECT Medication,COUNT(*) AS cnt
FROM healthcare
GROUP BY Medication
ORDER BY cnt DESC;

USE HealthCare;

------------------------------------------------------------
-- 1. CHECK PATIENT UNIQUENESS
------------------------------------------------------------

SELECT
    Name,
    Age,
    Gender,
    Blood_Type,
    COUNT(*) AS cnt
FROM healthcare
GROUP BY
    Name,
    Age,
    Gender,
    Blood_Type
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

------------------------------------------------------------
-- 2. CHECK SAME PATIENT MULTIPLE ADMISSIONS
------------------------------------------------------------

SELECT
    Name,
    COUNT(*) AS admission_count
FROM healthcare
GROUP BY Name
HAVING COUNT(*) > 1
ORDER BY admission_count DESC;

------------------------------------------------------------
-- 3. CHECK SAME PATIENT MULTIPLE CONDITIONS
------------------------------------------------------------

SELECT
    Name,
    COUNT(DISTINCT Medical_Condition) AS condition_count
FROM healthcare
GROUP BY Name
HAVING COUNT(DISTINCT Medical_Condition) > 1
ORDER BY condition_count DESC;

------------------------------------------------------------
-- 4. CHECK SAME PATIENT MULTIPLE DOCTORS
------------------------------------------------------------

SELECT
    Name,
    COUNT(DISTINCT Doctor) AS doctor_count
FROM healthcare
GROUP BY Name
HAVING COUNT(DISTINCT Doctor) > 1
ORDER BY doctor_count DESC;

------------------------------------------------------------
-- 5. CHECK SAME PATIENT MULTIPLE HOSPITALS
------------------------------------------------------------

SELECT
    Name,
    COUNT(DISTINCT Hospital) AS hospital_count
FROM healthcare
GROUP BY Name
HAVING COUNT(DISTINCT Hospital) > 1
ORDER BY hospital_count DESC;

------------------------------------------------------------
-- 6. CHECK DOCTOR ↔ HOSPITAL RELATIONSHIP
------------------------------------------------------------

SELECT
    Doctor,
    COUNT(DISTINCT Hospital) AS hospital_count
FROM healthcare
GROUP BY Doctor
HAVING COUNT(DISTINCT Hospital) > 1
ORDER BY hospital_count DESC;

------------------------------------------------------------
-- 7. CHECK HOSPITAL ↔ DOCTOR RELATIONSHIP
------------------------------------------------------------

SELECT
    Hospital,
    COUNT(DISTINCT Doctor) AS doctor_count
FROM healthcare
GROUP BY Hospital
HAVING COUNT(DISTINCT Doctor) > 1
ORDER BY doctor_count DESC;

------------------------------------------------------------
-- 8. CHECK DOCTOR ↔ CONDITION RELATIONSHIP
------------------------------------------------------------

SELECT
    Doctor,
    COUNT(DISTINCT Medical_Condition) AS condition_count
FROM healthcare
GROUP BY Doctor
HAVING COUNT(DISTINCT Medical_Condition) > 1
ORDER BY condition_count DESC;

------------------------------------------------------------
-- 9. CHECK HOSPITAL ↔ CONDITION RELATIONSHIP
------------------------------------------------------------

SELECT
    Hospital,
    COUNT(DISTINCT Medical_Condition) AS condition_count
FROM healthcare
GROUP BY Hospital
HAVING COUNT(DISTINCT Medical_Condition) > 1
ORDER BY condition_count DESC;

------------------------------------------------------------
-- 10. CHECK MEDICATION ↔ CONDITION RELATIONSHIP
------------------------------------------------------------

SELECT
    Medication,
    COUNT(DISTINCT Medical_Condition) AS condition_count
FROM healthcare
GROUP BY Medication
HAVING COUNT(DISTINCT Medical_Condition) > 1
ORDER BY condition_count DESC;

------------------------------------------------------------
-- 11. CHECK CONDITION ↔ MEDICATION RELATIONSHIP
------------------------------------------------------------

SELECT
    Medical_Condition,
    COUNT(DISTINCT Medication) AS medication_count
FROM healthcare
GROUP BY Medical_Condition
HAVING COUNT(DISTINCT Medication) > 1
ORDER BY medication_count DESC;

------------------------------------------------------------
-- 12. CHECK INSURANCE ↔ HOSPITAL RELATIONSHIP
------------------------------------------------------------

SELECT
    Insurance_Provider,
    COUNT(DISTINCT Hospital) AS hospital_count
FROM healthcare
GROUP BY Insurance_Provider
HAVING COUNT(DISTINCT Hospital) > 1
ORDER BY hospital_count DESC;

------------------------------------------------------------
-- 13. CHECK ROOM NUMBER REUSE
------------------------------------------------------------

SELECT
    Room_Number,
    COUNT(*) AS cnt
FROM healthcare
GROUP BY Room_Number
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

------------------------------------------------------------
-- 14. CHECK UNIQUE DOCTORS
------------------------------------------------------------

SELECT DISTINCT Doctor
FROM healthcare
ORDER BY Doctor;

------------------------------------------------------------
-- 15. CHECK UNIQUE HOSPITALS
------------------------------------------------------------

SELECT DISTINCT Hospital
FROM healthcare
ORDER BY Hospital;

------------------------------------------------------------
-- 16. CHECK UNIQUE MEDICAL CONDITIONS
------------------------------------------------------------

SELECT DISTINCT Medical_Condition
FROM healthcare
ORDER BY Medical_Condition;

------------------------------------------------------------
-- 17. CHECK UNIQUE MEDICATIONS
------------------------------------------------------------

SELECT DISTINCT Medication
FROM healthcare
ORDER BY Medication;

------------------------------------------------------------
-- 18. CHECK UNIQUE INSURANCE PROVIDERS
------------------------------------------------------------

SELECT DISTINCT Insurance_Provider
FROM healthcare
ORDER BY Insurance_Provider;


USE HealthCare;

USE HealthCare;

------------------------------------------------------------
-- =========================================================
--                 DROP TABLES IF EXISTS
-- =========================================================
------------------------------------------------------------

DROP TABLE IF EXISTS bridge_doctor_hospital;
DROP TABLE IF EXISTS fact_admissions;

DROP TABLE IF EXISTS dim_patients;
DROP TABLE IF EXISTS dim_doctors;
DROP TABLE IF EXISTS dim_hospitals;
DROP TABLE IF EXISTS dim_conditions;
DROP TABLE IF EXISTS dim_medications;
DROP TABLE IF EXISTS dim_insurance;
DROP TABLE IF EXISTS bridge_condition_medication;
DROP TABLE IF EXISTS bridge_patient_condition;

------------------------------------------------------------
-- =========================================================
--                 DIMENSION TABLES
-- =========================================================
------------------------------------------------------------

------------------------------------------------------------
-- 1. DIM PATIENTS
------------------------------------------------------------

CREATE TABLE dim_patients (

    patient_id INT IDENTITY(1,1) PRIMARY KEY,

    patient_name VARCHAR(150),

    age INT,

    gender VARCHAR(20),

    blood_type VARCHAR(10)
);

------------------------------------------------------------
-- 2. DIM DOCTORS
------------------------------------------------------------

CREATE TABLE dim_doctors (

    doctor_id INT IDENTITY(1,1) PRIMARY KEY,

    doctor_name VARCHAR(150)
);

------------------------------------------------------------
-- 3. DIM HOSPITALS
------------------------------------------------------------

CREATE TABLE dim_hospitals (

    hospital_id INT IDENTITY(1,1) PRIMARY KEY,

    hospital_name VARCHAR(200)
);

------------------------------------------------------------
-- 4. DIM CONDITIONS
------------------------------------------------------------

CREATE TABLE dim_conditions (

    condition_id INT IDENTITY(1,1) PRIMARY KEY,

    condition_name VARCHAR(100)
);

------------------------------------------------------------
-- 5. DIM MEDICATIONS
------------------------------------------------------------

CREATE TABLE dim_medications (

    medication_id INT IDENTITY(1,1) PRIMARY KEY,

    medication_name VARCHAR(100)
);

------------------------------------------------------------
-- 6. DIM INSURANCE
------------------------------------------------------------

CREATE TABLE dim_insurance (

    insurance_id INT IDENTITY(1,1) PRIMARY KEY,

    insurance_provider VARCHAR(100)
);

------------------------------------------------------------
-- =========================================================
--                 BRIDGE TABLE
-- =========================================================
------------------------------------------------------------

------------------------------------------------------------
-- DOCTOR ↔ HOSPITAL
------------------------------------------------------------

CREATE TABLE bridge_doctor_hospital (

    doctor_id INT,

    hospital_id INT,

    PRIMARY KEY (doctor_id, hospital_id),

    FOREIGN KEY (doctor_id)
    REFERENCES dim_doctors(doctor_id),

    FOREIGN KEY (hospital_id)
    REFERENCES dim_hospitals(hospital_id)
);

------------------------------------------------------------
-- =========================================================
--                   FACT TABLE
-- =========================================================
------------------------------------------------------------

CREATE TABLE fact_admissions (

    admission_id INT IDENTITY(1,1) PRIMARY KEY,

    patient_id INT,

    doctor_id INT,

    hospital_id INT,

    insurance_id INT,

    condition_id INT,

    medication_id INT,

    admission_date DATE,

    discharge_date DATE,

    billing_amount DECIMAL(12,2),

    room_number INT,

    admission_type VARCHAR(50),

    test_results VARCHAR(50),

    FOREIGN KEY (patient_id)
    REFERENCES dim_patients(patient_id),

    FOREIGN KEY (doctor_id)
    REFERENCES dim_doctors(doctor_id),

    FOREIGN KEY (hospital_id)
    REFERENCES dim_hospitals(hospital_id),

    FOREIGN KEY (insurance_id)
    REFERENCES dim_insurance(insurance_id),

    FOREIGN KEY (condition_id)
    REFERENCES dim_conditions(condition_id),

    FOREIGN KEY (medication_id)
    REFERENCES dim_medications(medication_id)
);

------------------------------------------------------------
-- =========================================================
--            INSERT INTO DIMENSION TABLES
-- =========================================================
------------------------------------------------------------

------------------------------------------------------------
-- INSERT PATIENTS
------------------------------------------------------------

INSERT INTO dim_patients (

    patient_name,
    age,
    gender,
    blood_type
)

SELECT DISTINCT

    UPPER(LTRIM(RTRIM(Name))),

    Age,

    Gender,

    Blood_Type

FROM healthcare;

------------------------------------------------------------
-- INSERT DOCTORS
------------------------------------------------------------

INSERT INTO dim_doctors (

    doctor_name
)

SELECT DISTINCT

    UPPER(LTRIM(RTRIM(Doctor)))

FROM healthcare;

------------------------------------------------------------
-- INSERT HOSPITALS
------------------------------------------------------------

INSERT INTO dim_hospitals (

    hospital_name
)

SELECT DISTINCT

    UPPER(LTRIM(RTRIM(Hospital)))

FROM healthcare;

------------------------------------------------------------
-- INSERT CONDITIONS
------------------------------------------------------------

INSERT INTO dim_conditions (

    condition_name
)

SELECT DISTINCT

    UPPER(LTRIM(RTRIM(Medical_Condition)))

FROM healthcare;

------------------------------------------------------------
-- INSERT MEDICATIONS
------------------------------------------------------------

INSERT INTO dim_medications (

    medication_name
)

SELECT DISTINCT

    UPPER(LTRIM(RTRIM(Medication)))

FROM healthcare;

------------------------------------------------------------
-- INSERT INSURANCE
------------------------------------------------------------

INSERT INTO dim_insurance (

    insurance_provider
)

SELECT DISTINCT

    UPPER(LTRIM(RTRIM(Insurance_Provider)))

FROM healthcare;

------------------------------------------------------------
-- =========================================================
--         INSERT INTO BRIDGE_DOCTOR_HOSPITAL
-- =========================================================
------------------------------------------------------------

INSERT INTO bridge_doctor_hospital (

    doctor_id,

    hospital_id
)

SELECT DISTINCT

    dd.doctor_id,

    dh.hospital_id

FROM healthcare h

JOIN dim_doctors dd
ON UPPER(LTRIM(RTRIM(h.Doctor))) = dd.doctor_name

JOIN dim_hospitals dh
ON UPPER(LTRIM(RTRIM(h.Hospital))) = dh.hospital_name;

------------------------------------------------------------
-- =========================================================
--             INSERT INTO FACT_ADMISSIONS
-- =========================================================
------------------------------------------------------------

INSERT INTO fact_admissions (

    patient_id,

    doctor_id,

    hospital_id,

    insurance_id,

    condition_id,

    medication_id,

    admission_date,

    discharge_date,

    billing_amount,

    room_number,

    admission_type,

    test_results
)

SELECT

    dp.patient_id,

    dd.doctor_id,

    dh.hospital_id,

    di.insurance_id,

    dc.condition_id,

    dm.medication_id,

    h.Date_of_Admission,

    h.Discharge_Date,

    h.Billing_Amount,

    h.Room_Number,

    UPPER(LTRIM(RTRIM(h.Admission_Type))),

    UPPER(LTRIM(RTRIM(h.Test_Results)))

FROM healthcare h

JOIN dim_patients dp
ON UPPER(LTRIM(RTRIM(h.Name))) = dp.patient_name
AND h.Age = dp.age
AND h.Gender = dp.gender
AND h.Blood_Type = dp.blood_type

JOIN dim_doctors dd
ON UPPER(LTRIM(RTRIM(h.Doctor))) = dd.doctor_name

JOIN dim_hospitals dh
ON UPPER(LTRIM(RTRIM(h.Hospital))) = dh.hospital_name

JOIN dim_insurance di
ON UPPER(LTRIM(RTRIM(h.Insurance_Provider))) = di.insurance_provider

JOIN dim_conditions dc
ON UPPER(LTRIM(RTRIM(h.Medical_Condition))) = dc.condition_name

JOIN dim_medications dm
ON UPPER(LTRIM(RTRIM(h.Medication))) = dm.medication_name;

------------------------------------------------------------
-- =========================================================
--                  VERIFY RECORD COUNTS
-- =========================================================
------------------------------------------------------------

SELECT COUNT(*) AS patients_count
FROM dim_patients;

SELECT COUNT(*) AS doctors_count
FROM dim_doctors;

SELECT COUNT(*) AS hospitals_count
FROM dim_hospitals;

SELECT COUNT(*) AS conditions_count
FROM dim_conditions;

SELECT COUNT(*) AS medications_count
FROM dim_medications;

SELECT COUNT(*) AS insurance_count
FROM dim_insurance;

SELECT COUNT(*) AS doctor_hospital_bridge_count
FROM bridge_doctor_hospital;

SELECT COUNT(*) AS admissions_count
FROM fact_admissions;

------------------------------------------------------------
-- =========================================================
--                 SAMPLE DATA VALIDATION
-- =========================================================
------------------------------------------------------------

SELECT TOP 20

    fa.admission_id,

    dp.patient_name,

    dd.doctor_name,

    dh.hospital_name,

    dc.condition_name,

    dm.medication_name,

    di.insurance_provider,

    fa.billing_amount,

    fa.admission_date,

    fa.discharge_date

FROM fact_admissions fa

JOIN dim_patients dp
ON fa.patient_id = dp.patient_id

JOIN dim_doctors dd
ON fa.doctor_id = dd.doctor_id

JOIN dim_hospitals dh
ON fa.hospital_id = dh.hospital_id

JOIN dim_conditions dc
ON fa.condition_id = dc.condition_id

JOIN dim_medications dm
ON fa.medication_id = dm.medication_id

JOIN dim_insurance di
ON fa.insurance_id = di.insurance_id;

USE HealthCare;

------------------------------------------------------------
-- =========================================================
-- DIM_PATIENTS
-- =========================================================
------------------------------------------------------------

-------------------------
-- NULL ANALYSIS
-------------------------

SELECT
    SUM(CASE WHEN patient_name IS NULL THEN 1 ELSE 0 END) AS null_patient_name,
    SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS null_age,
    SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END) AS null_gender,
    SUM(CASE WHEN blood_type IS NULL THEN 1 ELSE 0 END) AS null_blood_type
FROM dim_patients;

-------------------------
-- DUPLICATE ANALYSIS
-------------------------

SELECT
    patient_name,
    age,
    gender,
    blood_type,
    COUNT(*) AS cnt
FROM dim_patients
GROUP BY
    patient_name,
    age,
    gender,
    blood_type
HAVING COUNT(*) > 1;

-------------------------
-- STANDARDIZATION
-------------------------

UPDATE dim_patients
SET patient_name = UPPER(LTRIM(RTRIM(patient_name)))
WHERE patient_name IS NOT NULL;

-------------------------
-- BLANK VALUE CHECK
-------------------------

SELECT *
FROM dim_patients
WHERE patient_name = '';

-------------------------
-- INVALID AGE CHECK
-------------------------

SELECT *
FROM dim_patients
WHERE age < 0
   OR age > 120;

-------------------------
-- INVALID GENDER CHECK
-------------------------

SELECT DISTINCT gender
FROM dim_patients
WHERE gender NOT IN ('Male', 'Female');

-------------------------
-- INVALID BLOOD TYPE CHECK
-------------------------

SELECT DISTINCT blood_type
FROM dim_patients
WHERE blood_type NOT IN (
    'A+','A-',
    'B+','B-',
    'AB+','AB-',
    'O+','O-'
);

------------------------------------------------------------
-- =========================================================
-- DIM_DOCTORS
-- =========================================================
------------------------------------------------------------

-------------------------
-- NULL ANALYSIS
-------------------------

SELECT
    SUM(CASE WHEN doctor_name IS NULL THEN 1 ELSE 0 END) AS null_doctor_name
FROM dim_doctors;

-------------------------
-- DUPLICATE ANALYSIS
-------------------------

SELECT
    doctor_name,
    COUNT(*) AS cnt
FROM dim_doctors
GROUP BY doctor_name
HAVING COUNT(*) > 1;

-------------------------
-- STANDARDIZATION
-------------------------

UPDATE dim_doctors
SET doctor_name = UPPER(LTRIM(RTRIM(doctor_name)))
WHERE doctor_name IS NOT NULL;

-------------------------
-- BLANK VALUE CHECK
-------------------------

SELECT *
FROM dim_doctors
WHERE doctor_name = '';

------------------------------------------------------------
-- =========================================================
-- DIM_HOSPITALS
-- =========================================================
------------------------------------------------------------

-------------------------
-- NULL ANALYSIS
-------------------------

SELECT
    SUM(CASE WHEN hospital_name IS NULL THEN 1 ELSE 0 END) AS null_hospital_name
FROM dim_hospitals;

-------------------------
-- DUPLICATE ANALYSIS
-------------------------

SELECT
    hospital_name,
    COUNT(*) AS cnt
FROM dim_hospitals
GROUP BY hospital_name
HAVING COUNT(*) > 1;

-------------------------
-- STANDARDIZATION
-------------------------

UPDATE dim_hospitals
SET hospital_name = UPPER(LTRIM(RTRIM(hospital_name)))
WHERE hospital_name IS NOT NULL;

-------------------------
-- BLANK VALUE CHECK
-------------------------

SELECT *
FROM dim_hospitals
WHERE hospital_name = '';

------------------------------------------------------------
-- =========================================================
-- DIM_CONDITIONS
-- =========================================================
------------------------------------------------------------

-------------------------
-- NULL ANALYSIS
-------------------------

SELECT
    SUM(CASE WHEN condition_name IS NULL THEN 1 ELSE 0 END) AS null_condition_name
FROM dim_conditions;

-------------------------
-- DUPLICATE ANALYSIS
-------------------------

SELECT
    condition_name,
    COUNT(*) AS cnt
FROM dim_conditions
GROUP BY condition_name
HAVING COUNT(*) > 1;

-------------------------
-- STANDARDIZATION
-------------------------

UPDATE dim_conditions
SET condition_name = UPPER(LTRIM(RTRIM(condition_name)))
WHERE condition_name IS NOT NULL;

-------------------------
-- BLANK VALUE CHECK
-------------------------

SELECT *
FROM dim_conditions
WHERE condition_name = '';

------------------------------------------------------------
-- =========================================================
-- DIM_MEDICATIONS
-- =========================================================
------------------------------------------------------------

-------------------------
-- NULL ANALYSIS
-------------------------

SELECT
    SUM(CASE WHEN medication_name IS NULL THEN 1 ELSE 0 END) AS null_medication_name
FROM dim_medications;

-------------------------
-- DUPLICATE ANALYSIS
-------------------------

SELECT
    medication_name,
    COUNT(*) AS cnt
FROM dim_medications
GROUP BY medication_name
HAVING COUNT(*) > 1;

-------------------------
-- STANDARDIZATION
-------------------------

UPDATE dim_medications
SET medication_name = UPPER(LTRIM(RTRIM(medication_name)))
WHERE medication_name IS NOT NULL;

-------------------------
-- BLANK VALUE CHECK
-------------------------

SELECT *
FROM dim_medications
WHERE medication_name = '';

------------------------------------------------------------
-- =========================================================
-- DIM_INSURANCE
-- =========================================================
------------------------------------------------------------

-------------------------
-- NULL ANALYSIS
-------------------------

SELECT
    SUM(CASE WHEN insurance_provider IS NULL THEN 1 ELSE 0 END) AS null_insurance_provider
FROM dim_insurance;

-------------------------
-- DUPLICATE ANALYSIS
-------------------------

SELECT
    insurance_provider,
    COUNT(*) AS cnt
FROM dim_insurance
GROUP BY insurance_provider
HAVING COUNT(*) > 1;

-------------------------
-- STANDARDIZATION
-------------------------

UPDATE dim_insurance
SET insurance_provider = UPPER(LTRIM(RTRIM(insurance_provider)))
WHERE insurance_provider IS NOT NULL;

-------------------------
-- BLANK VALUE CHECK
-------------------------

SELECT *
FROM dim_insurance
WHERE insurance_provider = '';


------------------------------------------------------------
-- =========================================================
-- BRIDGE_DOCTOR_HOSPITAL
-- =========================================================
------------------------------------------------------------

-------------------------
-- DOCTOR FK ORPHAN CHECK
-------------------------

SELECT *
FROM bridge_doctor_hospital bdh
LEFT JOIN dim_doctors dd
ON bdh.doctor_id = dd.doctor_id
WHERE dd.doctor_id IS NULL;

-------------------------
-- HOSPITAL FK ORPHAN CHECK
-------------------------

SELECT *
FROM bridge_doctor_hospital bdh
LEFT JOIN dim_hospitals dh
ON bdh.hospital_id = dh.hospital_id
WHERE dh.hospital_id IS NULL;

-------------------------
-- DUPLICATE RELATIONSHIP CHECK
-------------------------

SELECT
    doctor_id,
    hospital_id,
    COUNT(*) AS cnt
FROM bridge_doctor_hospital
GROUP BY doctor_id, hospital_id
HAVING COUNT(*) > 1;

------------------------------------------------------------
-- =========================================================
-- FACT_ADMISSIONS
-- =========================================================
------------------------------------------------------------

-------------------------
-- NULL ANALYSIS
-------------------------

SELECT
    SUM(CASE WHEN patient_id IS NULL THEN 1 ELSE 0 END) AS null_patient_id,
    SUM(CASE WHEN doctor_id IS NULL THEN 1 ELSE 0 END) AS null_doctor_id,
    SUM(CASE WHEN hospital_id IS NULL THEN 1 ELSE 0 END) AS null_hospital_id,
    SUM(CASE WHEN insurance_id IS NULL THEN 1 ELSE 0 END) AS null_insurance_id,
    SUM(CASE WHEN admission_date IS NULL THEN 1 ELSE 0 END) AS null_admission_date,
    SUM(CASE WHEN discharge_date IS NULL THEN 1 ELSE 0 END) AS null_discharge_date,
    SUM(CASE WHEN billing_amount IS NULL THEN 1 ELSE 0 END) AS null_billing_amount,
    SUM(CASE WHEN room_number IS NULL THEN 1 ELSE 0 END) AS null_room_number,
    SUM(CASE WHEN admission_type IS NULL THEN 1 ELSE 0 END) AS null_admission_type,
    SUM(CASE WHEN test_results IS NULL THEN 1 ELSE 0 END) AS null_test_results
FROM fact_admissions;

-------------------------
-- PATIENT FK ORPHAN CHECK
-------------------------

SELECT *
FROM fact_admissions fa
LEFT JOIN dim_patients dp
ON fa.patient_id = dp.patient_id
WHERE dp.patient_id IS NULL;

-------------------------
-- DOCTOR FK ORPHAN CHECK
-------------------------

SELECT *
FROM fact_admissions fa
LEFT JOIN dim_doctors dd
ON fa.doctor_id = dd.doctor_id
WHERE dd.doctor_id IS NULL;

-------------------------
-- HOSPITAL FK ORPHAN CHECK
-------------------------

SELECT *
FROM fact_admissions fa
LEFT JOIN dim_hospitals dh
ON fa.hospital_id = dh.hospital_id
WHERE dh.hospital_id IS NULL;

-------------------------
-- INSURANCE FK ORPHAN CHECK
-------------------------

SELECT *
FROM fact_admissions fa
LEFT JOIN dim_insurance di
ON fa.insurance_id = di.insurance_id
WHERE di.insurance_id IS NULL;

-------------------------
-- INVALID BILLING CHECK
-------------------------

SELECT *
FROM fact_admissions
WHERE billing_amount < 0;

SELECT *
INTO negative_billing_backup2
FROM fact_admissions
WHERE billing_amount < 0;

DELETE
FROM fact_admissions
WHERE billing_amount < 0;

-------------------------
-- INVALID DATE CHECK
-------------------------

SELECT *
FROM fact_admissions
WHERE discharge_date < admission_date;

-------------------------
-- INVALID ROOM NUMBER CHECK
-------------------------

SELECT *
FROM fact_admissions
WHERE room_number <= 0;

-------------------------
-- INVALID ADMISSION TYPE CHECK
-------------------------

SELECT DISTINCT admission_type
FROM fact_admissions
WHERE admission_type NOT IN (
    'Emergency',
    'Urgent',
    'Elective'
);

-------------------------
-- STANDARDIZATION
-------------------------

UPDATE fact_admissions
SET admission_type = UPPER(LTRIM(RTRIM(admission_type)))
WHERE admission_type IS NOT NULL;

UPDATE fact_admissions
SET test_results = UPPER(LTRIM(RTRIM(test_results)))
WHERE test_results IS NOT NULL;

-------------------------
-- DUPLICATE ADMISSION CHECK
-------------------------

SELECT
    patient_id,
    doctor_id,
    hospital_id,
    admission_date,
    COUNT(*) AS cnt
FROM fact_admissions
GROUP BY
    patient_id,
    doctor_id,
    hospital_id,
    admission_date
HAVING COUNT(*) > 1;

SELECT *
FROM fact_admissions
WHERE patient_id IN
(
    SELECT patient_id
    FROM fact_admissions
    GROUP BY
        patient_id,
        doctor_id,
        hospital_id,
        admission_date
    HAVING COUNT(*) > 1
)
ORDER BY patient_id;

WITH cte AS
(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY
                   patient_id,
                   doctor_id,
                   hospital_id,
                   insurance_id,
                   admission_date,
                   discharge_date,
                   billing_amount,
                   room_number,
                   admission_type,
                   test_results
               ORDER BY admission_id
           ) AS rn
    FROM fact_admissions
)

DELETE FROM cte
WHERE rn > 1;


USE HealthCare;

--EXECUTIVE / KPI QUESTIONS
--What is the total revenue generated by the hospitals?
SELECT SUM(billing_amount) AS total_revenue
FROM fact_admissions

SELECT dh.hospital_name,SUM(f.billing_amount) AS total_revenue
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON f.hospital_id = dh.hospital_id
GROUP BY dh.hospital_name
ORDER BY total_revenue DESC;

--What is the total number of admissions?
SELECT COUNT(*) AS total_admissions
FROM fact_admissions

SELECT dh.hospital_name,COUNT(*) AS total_admissions
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON dh.hospital_id = f.hospital_id
GROUP BY dh.hospital_name
ORDER BY total_admissions DESC;

--What is the average billing amount per admission?
SELECT AVG(billing_amount) AS avg_billing_amount
FROM fact_admissions

-- What is the average patient stay duration?
SELECT AVG(DAY(discharge_date) - DAY(admission_date)) AS avg_stay_duration
FROM fact_admissions
WHERE discharge_date > admission_date

-- What is the monthly revenue trend?
SELECT YEAR(discharge_date) AS year_,MONTH(discharge_date) AS month_,SUM(billing_amount) AS revenue_generated
FROM fact_admissions
GROUP BY YEAR(discharge_date),MONTH(discharge_date)
ORDER BY year_,month_

-- What is the monthly admission trend?
SELECT YEAR(discharge_date) AS year_,MONTH(discharge_date) AS month_,count(admission_id) AS no_of_admissions
FROM fact_admissions
GROUP BY YEAR(discharge_date),MONTH(discharge_date)
ORDER BY year_,month_

--PATIENT ANALYTICS QUESTIONS
--What is the gender distribution of patients?
SELECT dp.gender,COUNT(*) AS total_by_gender
FROM fact_admissions AS f
JOIN dim_patients AS dp
ON dp.patient_id = f.patient_id
GROUP BY dp.gender

--What is the age-group distribution of patients?
SELECT CASE 
				WHEN age BETWEEN 0 AND 10 THEN '0-10'
				WHEN age BETWEEN 11 AND 20 THEN '11-20'
				WHEN age BETWEEN 21 AND 30 THEN '21-30'
				WHEN age BETWEEN 31 AND 40 THEN '31-40'
				WHEN age BETWEEN 41 AND 50 THEN '41-50'
				WHEN age BETWEEN 51 AND 60 THEN '51-60'
				WHEN age BETWEEN 61 AND 70 THEN '61-70'
				WHEN age BETWEEN 71 AND 80 THEN '71-80'
				WHEN age BETWEEN 81 AND 90 THEN '81-90'
				WHEN age BETWEEN 91 AND 100 THEN '91-100'
				ELSE '100+'
			END AS age_group,COUNT(*) AS no_of_patients
	FROM dim_patients
	GROUP BY 
			CASE 
				WHEN age BETWEEN 0 AND 10 THEN '0-10'
				WHEN age BETWEEN 11 AND 20 THEN '11-20'
				WHEN age BETWEEN 21 AND 30 THEN '21-30'
				WHEN age BETWEEN 31 AND 40 THEN '31-40'
				WHEN age BETWEEN 41 AND 50 THEN '41-50'
				WHEN age BETWEEN 51 AND 60 THEN '51-60'
				WHEN age BETWEEN 61 AND 70 THEN '61-70'
				WHEN age BETWEEN 71 AND 80 THEN '71-80'
				WHEN age BETWEEN 81 AND 90 THEN '81-90'
				WHEN age BETWEEN 91 AND 100 THEN '91-100'
				ELSE '100+'
			END
	ORDER BY no_of_patients DESC


--Which blood type is most common among patients?
SELECT blood_type, COUNT(*) AS total_patients
FROM dim_patients
GROUP BY blood_type
ORDER BY total_patients DESC;

-- Which patients have the highest number of admissions?
SELECT dp.patient_id,dp.patient_name,COUNT(*) AS no_of_admissions
FROM fact_admissions AS f
JOIN dim_patients AS dp
ON dp.patient_id = f.patient_id
GROUP BY dp.patient_id,dp.patient_name
ORDER BY no_of_admissions DESC;

-- Which patients are associated with the highest billing amounts?
SELECT dp.patient_id,dp.patient_name,SUM(billing_amount) AS total_billing_amount
FROM fact_admissions AS f
JOIN dim_patients AS dp
ON dp.patient_id = f.patient_id
GROUP BY dp.patient_id,dp.patient_name
ORDER BY total_billing_amount DESC;

-- Which patients have multiple medical conditions?


-- Which patients visited multiple hospitals?
SELECT patient_id,COUNT(*) AS no_of_hospitals
FROM fact_admissions
GROUP BY patient_id
HAVING COUNT(*) > 1
ORDER BY no_of_hospitals DESC;

SELECT dp.patient_id,dp.patient_name,COUNT(DISTINCT f.hospital_id) AS no_of_hospitals
FROM fact_admissions AS f
JOIN dim_patients AS dp
ON dp.patient_id = f.patient_id
GROUP BY dp.patient_id,dp.patient_name
ORDER BY no_of_hospitals DESC;


-- Which patients consulted the highest number of doctors?
SELECT dp.patient_id,dp.patient_name,COUNT(DISTINCT f.doctor_id) AS total_no_of_doctors
FROM fact_admissions AS f
JOIN dim_patients AS dp
ON dp.patient_id = f.patient_id
GROUP BY dp.patient_id,dp.patient_name
ORDER BY total_no_of_doctors DESC;



-- HOSPITAL ANALYTICS QUESTIONS
--Which hospitals received the highest number of admissions?
SELECT dh.hospital_id, dh.hospital_name,COUNT(DISTINCT admission_id) AS total_admissions
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON dh.hospital_id = f.hospital_id
GROUP BY dh.hospital_id, dh.hospital_name
ORDER BY total_admissions DESC;

--Which hospitals generated the highest revenue?
SELECT dh.hospital_id, dh.hospital_name,SUM(f.billing_amount) AS total_billing_amount
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON dh.hospital_id = f.hospital_id
GROUP BY dh.hospital_id, dh.hospital_name
ORDER BY total_billing_amount DESC;

-- Which hospitals have the highest average billing amount?
SELECT TOP 5 WITH TIES dh.hospital_id,dh.hospital_name,AVG(f.billing_amount) AS average_billing_amount
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON f.hospital_id = dh.hospital_id
GROUP BY dh.hospital_id,dh.hospital_name
ORDER BY average_billing_amount DESC;

-- Which hospitals handled the highest number of emergency admissions?
SELECT dh.hospital_id,dh.hospital_name,COUNT(*) AS no_of_emergency_cases
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON f.hospital_id = dh.hospital_id
WHERE f.admission_type = 'Emergency'
GROUP BY dh.hospital_id,dh.hospital_name
ORDER BY no_of_emergency_cases DESC;

-- Which hospitals treated the highest number of unique patients?
SELECT dh.hospital_id, dh.hospital_name,COUNT(DISTINCT f.patient_id) AS total_no_of_unique_patients
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON dh.hospital_id = f.hospital_id
GROUP BY dh.hospital_id, dh.hospital_name
ORDER BY total_no_of_unique_patients DESC;

-- Which hospitals are associated with the highest number of doctors?
SELECT dh.hospital_id, dh.hospital_name,COUNT(DISTINCT f.doctor_id) AS total_no_of_doctors
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON dh.hospital_id = f.hospital_id
GROUP BY dh.hospital_id, dh.hospital_name
ORDER BY total_no_of_doctors DESC;

SELECT hospital_id,COUNT(*) AS cnt
FROM bridge_doctor_hospital
GROUP BY hospital_id
ORDER BY cnt DESC;

--DOCTOR ANALYTICS QUESTIONS
--Which doctors handled the highest number of admissions?
SELECT dd.doctor_id, dd.doctor_name,COUNT(*) AS total_admissions
FROM fact_admissions AS f
JOIN dim_doctors AS dd
ON f.doctor_id = dd.doctor_id
GROUP BY dd.doctor_id, dd.doctor_name
ORDER BY total_admissions DESC;

--Which doctors generated the highest revenue?
SELECT dd.doctor_id, dd.doctor_name,SUM(f.billing_amount) AS total_revenue
FROM fact_admissions AS f
JOIN dim_doctors AS dd
ON f.doctor_id = dd.doctor_id
GROUP BY dd.doctor_id, dd.doctor_name
ORDER BY total_revenue DESC;

--Which doctors treated the highest number of unique patients?
SELECT dd.doctor_id, dd.doctor_name,COUNT(DISTINCT f.patient_id) AS total_unique
FROM fact_admissions AS f
JOIN dim_doctors AS dd
ON f.doctor_id = dd.doctor_id
GROUP BY dd.doctor_id, dd.doctor_name
ORDER BY total_unique DESC;

-- Which doctors are associated with the most hospitals?
SELECT doctor_id,COUNT(*) AS total_hospitals
FROM bridge_doctor_hospital
GROUP BY doctor_id
ORDER BY total_hospitals DESC;

-- Which doctors handled the highest number of emergency cases?
SELECT dd.doctor_id, dd.doctor_name,COUNT(*) AS total_emergency_cases
FROM fact_admissions AS f
JOIN dim_doctors AS dd
ON f.doctor_id = dd.doctor_id
WHERE f.admission_type = 'Emergency'
GROUP BY dd.doctor_id, dd.doctor_name
ORDER BY total_emergency_cases DESC;

-- Which doctors treated the widest variety of medical conditions?

-- MEDICAL CONDITION ANALYTICS QUESTIONS
USE HealthCare;

SELECT *
FROM fact_admissions;
-- What are the most common medical conditions?
SELECT dc.condition_name,COUNT(*) AS total
FROM fact_admissions AS f
JOIN dim_conditions AS dc
ON f.condition_id = dc.condition_id
GROUP BY dc.condition_name
ORDER BY total DESC;

-- Which medical conditions generated the highest revenue?
SELECT dc.condition_name,SUM(f.billing_amount) AS total_revenue
FROM fact_admissions AS f
JOIN dim_conditions AS dc
ON f.condition_id = dc.condition_id
GROUP BY dc.condition_name
ORDER BY total_revenue DESC;

-- Which medical conditions resulted in the longest average stay duration?  -- error occured
SELECT dc.condition_name,AVG(DAY(admission_type) - DAY(discharge_date)) AS total_avg_time
FROM fact_admissions AS f
JOIN dim_conditions AS dc
ON f.condition_id = dc.condition_id
GROUP BY dc.condition_name
ORDER BY total_avg_time DESC;

-- Which medical conditions required the highest number of medications?
SELECT dc.condition_name,COUNT(DISTINCT f.medication_id) AS total_medication_conditions
FROM fact_admissions AS f
JOIN dim_conditions AS dc
ON f.condition_id = dc.condition_id
GROUP BY dc.condition_name
ORDER BY total_medication_conditions DESC;

-- Which conditions are most associated with emergency admissions?
SELECT dc.condition_name,COUNT(*) AS total_emergency_admissions
FROM fact_admissions AS f
JOIN dim_conditions AS dc
ON f.condition_id = dc.condition_id
WHERE f.admission_type = 'Emergency'
GROUP BY dc.condition_name
ORDER BY total_emergency_admissions DESC;

-- Which conditions affect the highest number of unique patients?
SELECT dc.condition_name,COUNT(DISTINCT f.patient_id) AS total_unique
FROM fact_admissions AS f
JOIN dim_conditions AS dc
ON f.condition_id = dc.condition_id
GROUP BY dc.condition_name
ORDER BY total_unique DESC;

-- MEDICATION ANALYTICS QUESTIONS
-- What are the most frequently prescribed medications?
SELECT dm.medication_name,COUNT(*) AS total_prescribed_medications
FROM fact_admissions AS f
JOIN dim_medications AS dm
ON f.medication_id = dm.medication_id
GROUP BY dm.medication_name
ORDER BY total_prescribed_medications DESC;

-- Which medications are associated with the highest billing amounts?
SELECT dm.medication_name,SUM(f.billing_amount) AS total_amount
FROM fact_admissions AS f
JOIN dim_medications AS dm
ON f.medication_id = dm.medication_id
GROUP BY dm.medication_name
ORDER BY total_amount DESC;

-- Which medications are used across the highest number of conditions?
SELECT dm.medication_name,COUNT(DISTINCT f.condition_id) AS total
FROM fact_admissions AS f
JOIN dim_medications AS dm
ON f.medication_id = dm.medication_id
GROUP BY dm.medication_name
ORDER BY total DESC;

-- Which medications are associated with the longest patient stays? solve it and tell me

-- Which medications are most commonly used in emergency admissions?
SELECT dm.medication_name,COUNT(*) AS total
FROM fact_admissions AS f
JOIN dim_medications AS dm
ON f.medication_id = dm.medication_id
WHERE f.admission_type = 'Emergency'
GROUP BY dm.medication_name
ORDER BY total DESC;

--INSURANCE ANALYTICS QUESTIONS
--Which insurance providers are used most frequently?
SELECT di.insurance_provider,COUNT(*) AS total
FROM fact_admissions AS f
JOIN dim_insurance AS di
ON f.insurance_id = di.insurance_id
GROUP BY di.insurance_provider
ORDER BY total DESC;


--Which insurance providers contribute the highest revenue?
SELECT di.insurance_provider,SUM(f.billing_amount) AS total
FROM fact_admissions AS f
JOIN dim_insurance AS di
ON f.insurance_id = di.insurance_id
GROUP BY di.insurance_provider
ORDER BY total DESC;
--Which insurance providers are associated with the highest average billing amount?
SELECT di.insurance_provider,AVG(f.billing_amount) AS total
FROM fact_admissions AS f
JOIN dim_insurance AS di
ON f.insurance_id = di.insurance_id
GROUP BY di.insurance_provider
ORDER BY total DESC;
--Which insurance providers are accepted across the highest number of hospitals?
SELECT di.insurance_provider,SUM(f.billing_amount) AS total
FROM fact_admissions AS f
JOIN dim_insurance AS di
ON f.insurance_id = di.insurance_id
GROUP BY di.insurance_provider
ORDER BY total DESC;
--Which insurance providers are associated with the highest emergency admissions?
SELECT di.insurance_provider,COUNT(*) AS total
FROM fact_admissions AS f
JOIN dim_insurance AS di
ON f.insurance_id = di.insurance_id
WHERE f.admission_type = 'Emergency'
GROUP BY di.insurance_provider
ORDER BY total DESC;

--OPERATIONAL ANALYTICS QUESTIONS
--What is the distribution of admission types?
SELECT admission_type,COUNT(*) AS distribution_
FROM fact_admissions
GROUP BY admission_type
ORDER BY distribution_ DESC;
--Which admission type generates the highest revenue?
SELECT admission_type,SUM(billing_amount) AS revenue_
FROM fact_admissions
GROUP BY admission_type
ORDER BY revenue_ DESC;
--Which admission type results in the longest average stay?  --solve it and tell me

--Which rooms are utilized most frequently?
SELECT room_number,COUNT(*) AS total
FROM fact_admissions
GROUP BY room_number
ORDER BY total DESC;

--What is the average billing amount by admission type?
SELECT admission_type,AVG(billing_amount) AS avg_revenue_
FROM fact_admissions
GROUP BY admission_type
ORDER BY avg_revenue_ DESC;

--What percentage of admissions are emergency admissions?
WITH total AS(
	SELECT COUNT(*) AS total_admissions
	FROM fact_admissions
), emergency_admissions AS(
	SELECT COUNT(*) AS total_emergency_admissions
	FROM fact_admissions
	WHERE admission_type = 'Emergency'
)

SELECT total_admissions, total_emergency_admissions, (total_emergency_admissions*100.0/total_admissions) AS percentage_of_emergency_admissions
FROM emergency_admissions
CROSS JOIN total

--TIME-BASED ANALYTICS QUESTIONS
--Which month recorded the highest admissions?

SELECT TOP 1 WITH TIES YEAR(admission_date) AS year_,MONTH(admission_date) AS month_,COUNT(*) AS total_admissions
FROM fact_admissions
GROUP BY YEAR(admission_date),MONTH(admission_date)
ORDER BY total_admissions DESC;

--Which month generated the highest revenue?
SELECT TOP 1 WITH TIES YEAR(admission_date) AS year_,MONTH(admission_date) AS month_,SUM(billing_amount) AS total_amount
FROM fact_admissions
GROUP BY YEAR(admission_date),MONTH(admission_date)
ORDER BY total_amount DESC;

--What is the yearly growth trend in admissions?
SELECT YEAR(admission_date) AS year_,COUNT(*) AS total_admissions
FROM fact_admissions
GROUP BY YEAR(admission_date)
ORDER BY YEAR(admission_date) ASC;

--What is the yearly growth trend in revenue?
SELECT YEAR(admission_date) AS year_,SUM(billing_amount) AS total_revenue
FROM fact_admissions
GROUP BY YEAR(admission_date)
ORDER BY YEAR(admission_date) ASC;

--Which days/months show peak hospital activity? solve and tell me

--What is the average monthly billing trend?
SELECT YEAR(admission_date) AS year_,MONTH(admission_date) AS month_,AVG(billing_amount) AS total_amount
FROM fact_admissions
GROUP BY YEAR(admission_date),MONTH(admission_date)
ORDER BY YEAR(admission_date),MONTH(admission_date);

--ADVANCED BUSINESS ANALYTICS QUESTIONS
--Which patients were readmitted multiple times within short durations?

--Which hospitals contribute the highest percentage of total revenue?
WITH total AS (
	SELECT SUM(billing_amount) AS total_revenue
	FROM fact_admissions
), total_by_hospital AS(
	SELECT dh.hospital_name, SUM(f.billing_amount) AS revenue_by_hospital
	FROM fact_admissions AS f
	JOIN dim_hospitals AS dh
	ON dh.hospital_id = f.hospital_id
	GROUP BY dh.hospital_name
)

SELECT tbh.hospital_name,t.total_revenue, tbh.revenue_by_hospital,(tbh.revenue_by_hospital*100.0/t.total_revenue) AS contribution_to_total_revenue
FROM total_by_hospital AS tbh
CROSS JOIN total AS t
ORDER BY contribution_to_total_revenue DESC;

--Which doctors contribute the highest percentage of total revenue?
WITH total AS (
	SELECT SUM(billing_amount) AS total_revenue
	FROM fact_admissions
), total_by_doctor AS(
	SELECT dd.doctor_name, SUM(f.billing_amount) AS revenue_by_doctor
	FROM fact_admissions AS f
	JOIN dim_doctors AS dd
	ON dd.doctor_id = f.doctor_id
	GROUP BY dd.doctor_name
)

SELECT tbd.doctor_name,t.total_revenue, tbd.revenue_by_doctor,(tbd.revenue_by_doctor*100.0/t.total_revenue) AS contribution_to_total_revenue
FROM total_by_doctor AS tbd
CROSS JOIN total AS t
ORDER BY contribution_to_total_revenue DESC;

--Which conditions are associated with repeat admissions?
SELECT dc.condition_name, COUNT(*) AS total_repeated_admissions
FROM fact_admissions AS f
JOIN dim_conditions AS dc
ON dc.condition_id = f.condition_id
GROUP BY dc.condition_name
ORDER BY total_repeated_admissions DESC;

--Which hospitals have the highest average revenue per patient?
SELECT dh.hospital_name, AVG(f.billing_amount) AS avg_revenue_by_hospital
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON dh.hospital_id = f.hospital_id
GROUP BY dh.hospital_name
ORDER BY avg_revenue_by_hospital DESC;



--Which doctors have the highest average billing per admission?
SELECT dd.doctor_name, SUM(f.billing_amount) AS avg_revenue_by_doctor
FROM fact_admissions AS f
JOIN dim_doctors AS dd
ON dd.doctor_id = f.doctor_id
GROUP BY dd.doctor_name
ORDER BY avg_revenue_by_doctor DESC;

--Which insurance providers dominate in high-cost admissions?
SELECT di.insurance_provider, AVG(f.billing_amount) AS avg_revenue_by_insurance_provider
FROM fact_admissions AS f
JOIN dim_insurance AS di
ON di.insurance_id = f.insurance_id
GROUP BY di.insurance_provider
ORDER BY avg_revenue_by_insurance_provider DESC;


--Which combinations of condition and medication occur most frequently?

--Which hospitals handle the highest number of critical/emergency cases?
SELECT dh.hospital_name, COUNT(*) AS cnt_of_emergency_cases
FROM fact_admissions AS f
JOIN dim_hospitals AS dh
ON dh.hospital_id = f.hospital_id
WHERE f.admission_type = 'Emergency'
GROUP BY dh.hospital_name
ORDER BY cnt_of_emergency_cases DESC;

--Which conditions are associated with the highest room utilization?
SELECT dc.condition_name, f.room_number,COUNT(*) AS cnt_of_room_number
FROM fact_admissions AS f
JOIN dim_conditions AS dc
ON dc.condition_id = f.condition_id
GROUP BY dc.condition_name,f.room_number
ORDER BY cnt_of_room_number DESC;

SELECT dc.condition_name,COUNT(*) AS cnt_of_room_number
FROM fact_admissions AS f
JOIN dim_conditions AS dc
ON dc.condition_id = f.condition_id
GROUP BY dc.condition_name
ORDER BY cnt_of_room_number DESC;
-- Which patients generate the highest lifetime billing value?
SELECT TOP 25 WITH TIES dp.patient_id, dp.patient_name,SUM(f.billing_amount) as lifetime_billing_value
FROM fact_admissions AS f
JOIN dim_patients AS dp
ON f.patient_id = dp.patient_id
GROUP BY dp.patient_id, dp.patient_name
ORDER BY lifetime_billing_value DESC;



USE HealthCare;

------------------------------------------------------------
-- =========================================================
--                    IMPORTANT VIEWS
-- =========================================================
------------------------------------------------------------

------------------------------------------------------------
-- 1. PATIENT SUMMARY VIEW
------------------------------------------------------------

CREATE VIEW vw_patient_summary AS
SELECT
    dp.patient_id,
    dp.patient_name,
    dp.age,
    dp.gender,
    dp.blood_type,
    COUNT(fa.admission_id) AS total_admissions,
    SUM(fa.billing_amount) AS total_billing,
    AVG(fa.billing_amount) AS avg_billing
FROM dim_patients dp
LEFT JOIN fact_admissions fa
ON dp.patient_id = fa.patient_id
GROUP BY
    dp.patient_id,
    dp.patient_name,
    dp.age,
    dp.gender,
    dp.blood_type;

------------------------------------------------------------
-- 2. HOSPITAL PERFORMANCE VIEW
------------------------------------------------------------

CREATE VIEW vw_hospital_performance AS
SELECT
    dh.hospital_id,
    dh.hospital_name,
    COUNT(fa.admission_id) AS total_admissions,
    COUNT(DISTINCT fa.patient_id) AS unique_patients,
    SUM(fa.billing_amount) AS total_revenue,
    AVG(fa.billing_amount) AS avg_billing
FROM dim_hospitals dh
LEFT JOIN fact_admissions fa
ON dh.hospital_id = fa.hospital_id
GROUP BY
    dh.hospital_id,
    dh.hospital_name;

------------------------------------------------------------
-- 3. DOCTOR PERFORMANCE VIEW
------------------------------------------------------------

CREATE VIEW vw_doctor_performance AS
SELECT
    dd.doctor_id,
    dd.doctor_name,
    COUNT(fa.admission_id) AS total_admissions,
    COUNT(DISTINCT fa.patient_id) AS unique_patients,
    SUM(fa.billing_amount) AS total_revenue,
    AVG(fa.billing_amount) AS avg_billing
FROM dim_doctors dd
LEFT JOIN fact_admissions fa
ON dd.doctor_id = fa.doctor_id
GROUP BY
    dd.doctor_id,
    dd.doctor_name;

------------------------------------------------------------
-- 4. INSURANCE ANALYTICS VIEW
------------------------------------------------------------

CREATE VIEW vw_insurance_analytics AS
SELECT
    di.insurance_id,
    di.insurance_provider,
    COUNT(fa.admission_id) AS total_admissions,
    SUM(fa.billing_amount) AS total_revenue,
    AVG(fa.billing_amount) AS avg_billing
FROM dim_insurance di
LEFT JOIN fact_admissions fa
ON di.insurance_id = fa.insurance_id
GROUP BY
    di.insurance_id,
    di.insurance_provider;

------------------------------------------------------------
-- 5. CONDITION ANALYTICS VIEW
------------------------------------------------------------

CREATE VIEW vw_condition_analytics AS
SELECT
    dc.condition_id,
    dc.condition_name,
    COUNT(DISTINCT bpc.patient_id) AS total_patients
FROM dim_conditions dc
LEFT JOIN bridge_patient_condition bpc
ON dc.condition_id = bpc.condition_id
GROUP BY
    dc.condition_id,
    dc.condition_name;

------------------------------------------------------------
-- 6. MEDICATION ANALYTICS VIEW
------------------------------------------------------------

CREATE VIEW vw_medication_analytics AS
SELECT
    dm.medication_id,
    dm.medication_name,
    COUNT(DISTINCT bcm.condition_id) AS total_conditions
FROM dim_medications dm
LEFT JOIN bridge_condition_medication bcm
ON dm.medication_id = bcm.medication_id
GROUP BY
    dm.medication_id,
    dm.medication_name;

------------------------------------------------------------
-- 7. MONTHLY REVENUE VIEW
------------------------------------------------------------

CREATE VIEW vw_monthly_revenue AS
SELECT
    YEAR(admission_date) AS admission_year,
    MONTH(admission_date) AS admission_month,
    COUNT(admission_id) AS total_admissions,
    SUM(billing_amount) AS total_revenue,
    AVG(billing_amount) AS avg_billing
FROM fact_admissions
GROUP BY
    YEAR(admission_date),
    MONTH(admission_date);

------------------------------------------------------------
-- 8. ADMISSION TYPE ANALYTICS VIEW
------------------------------------------------------------

CREATE VIEW vw_admission_type_analytics AS
SELECT
    admission_type,
    COUNT(*) AS total_admissions,
    SUM(billing_amount) AS total_revenue,
    AVG(billing_amount) AS avg_billing
FROM fact_admissions
GROUP BY admission_type;

------------------------------------------------------------
-- 9. PATIENT CONDITION VIEW
------------------------------------------------------------

CREATE VIEW vw_patient_conditions AS
SELECT
    dp.patient_id,
    dp.patient_name,
    dc.condition_name
FROM bridge_patient_condition bpc
JOIN dim_patients dp
ON bpc.patient_id = dp.patient_id
JOIN dim_conditions dc
ON bpc.condition_id = dc.condition_id;

------------------------------------------------------------
-- 10. DOCTOR HOSPITAL VIEW
------------------------------------------------------------

CREATE VIEW vw_doctor_hospital AS
SELECT
    dd.doctor_id,
    dd.doctor_name,
    dh.hospital_id,
    dh.hospital_name
FROM bridge_doctor_hospital bdh
JOIN dim_doctors dd
ON bdh.doctor_id = dd.doctor_id
JOIN dim_hospitals dh
ON bdh.hospital_id = dh.hospital_id;

------------------------------------------------------------
-- =========================================================
--                IMPORTANT STORED PROCEDURES
-- =========================================================
------------------------------------------------------------

------------------------------------------------------------
-- 1. GET PATIENT HISTORY
------------------------------------------------------------

CREATE PROCEDURE sp_get_patient_history
    @patient_id INT
AS
BEGIN

    SELECT
        fa.admission_id,
        dp.patient_name,
        dd.doctor_name,
        dh.hospital_name,
        di.insurance_provider,
        fa.admission_date,
        fa.discharge_date,
        fa.billing_amount,
        fa.room_number,
        fa.admission_type
    FROM fact_admissions fa
    JOIN dim_patients dp
    ON fa.patient_id = dp.patient_id
    JOIN dim_doctors dd
    ON fa.doctor_id = dd.doctor_id
    JOIN dim_hospitals dh
    ON fa.hospital_id = dh.hospital_id
    JOIN dim_insurance di
    ON fa.insurance_id = di.insurance_id
    WHERE fa.patient_id = @patient_id;

END;

------------------------------------------------------------
-- 2. GET HOSPITAL REVENUE
------------------------------------------------------------

CREATE PROCEDURE sp_get_hospital_revenue
AS
BEGIN

    SELECT
        dh.hospital_name,
        SUM(fa.billing_amount) AS total_revenue
    FROM fact_admissions fa
    JOIN dim_hospitals dh
    ON fa.hospital_id = dh.hospital_id
    GROUP BY dh.hospital_name
    ORDER BY total_revenue DESC;

END;

------------------------------------------------------------
-- 3. GET DOCTOR PERFORMANCE
------------------------------------------------------------

CREATE PROCEDURE sp_get_doctor_performance
AS
BEGIN

    SELECT
        dd.doctor_name,
        COUNT(fa.admission_id) AS total_admissions,
        COUNT(DISTINCT fa.patient_id) AS unique_patients,
        SUM(fa.billing_amount) AS total_revenue
    FROM fact_admissions fa
    JOIN dim_doctors dd
    ON fa.doctor_id = dd.doctor_id
    GROUP BY dd.doctor_name
    ORDER BY total_revenue DESC;

END;

------------------------------------------------------------
-- 4. GET MONTHLY REVENUE
------------------------------------------------------------

CREATE PROCEDURE sp_get_monthly_revenue
AS
BEGIN

    SELECT
        YEAR(admission_date) AS admission_year,
        MONTH(admission_date) AS admission_month,
        SUM(billing_amount) AS total_revenue
    FROM fact_admissions
    GROUP BY
        YEAR(admission_date),
        MONTH(admission_date)
    ORDER BY admission_year, admission_month;

END;

------------------------------------------------------------
-- 5. GET CONDITION ANALYTICS
------------------------------------------------------------

CREATE PROCEDURE sp_get_condition_analytics
AS
BEGIN

    SELECT
        dc.condition_name,
        COUNT(DISTINCT bpc.patient_id) AS total_patients
    FROM bridge_patient_condition bpc
    JOIN dim_conditions dc
    ON bpc.condition_id = dc.condition_id
    GROUP BY dc.condition_name
    ORDER BY total_patients DESC;

END;

------------------------------------------------------------
-- 6. GET INSURANCE ANALYTICS
------------------------------------------------------------

CREATE PROCEDURE sp_get_insurance_analytics
AS
BEGIN

    SELECT
        di.insurance_provider,
        COUNT(fa.admission_id) AS total_admissions,
        SUM(fa.billing_amount) AS total_revenue
    FROM fact_admissions fa
    JOIN dim_insurance di
    ON fa.insurance_id = di.insurance_id
    GROUP BY di.insurance_provider
    ORDER BY total_revenue DESC;

END;

------------------------------------------------------------
-- 7. GET PATIENT ADMISSION COUNT
------------------------------------------------------------

CREATE PROCEDURE sp_get_patient_admission_count
AS
BEGIN

    SELECT
        dp.patient_id,
        dp.patient_name,
        COUNT(fa.admission_id) AS total_admissions
    FROM dim_patients dp
    LEFT JOIN fact_admissions fa
    ON dp.patient_id = fa.patient_id
    GROUP BY
        dp.patient_id,
        dp.patient_name
    ORDER BY total_admissions DESC;

END;

------------------------------------------------------------
-- 8. GET TOP REVENUE DOCTORS
------------------------------------------------------------

CREATE PROCEDURE sp_get_top_revenue_doctors
    @top_n INT
AS
BEGIN

    SELECT TOP (@top_n)
        dd.doctor_name,
        SUM(fa.billing_amount) AS total_revenue
    FROM fact_admissions fa
    JOIN dim_doctors dd
    ON fa.doctor_id = dd.doctor_id
    GROUP BY dd.doctor_name
    ORDER BY total_revenue DESC;

END;

------------------------------------------------------------
-- 9. GET TOP REVENUE HOSPITALS
------------------------------------------------------------

CREATE PROCEDURE sp_get_top_revenue_hospitals
    @top_n INT
AS
BEGIN

    SELECT TOP (@top_n)
        dh.hospital_name,
        SUM(fa.billing_amount) AS total_revenue
    FROM fact_admissions fa
    JOIN dim_hospitals dh
    ON fa.hospital_id = dh.hospital_id
    GROUP BY dh.hospital_name
    ORDER BY total_revenue DESC;

END;

------------------------------------------------------------
-- 10. GET ADMISSION TYPE ANALYTICS
------------------------------------------------------------

CREATE PROCEDURE sp_get_admission_type_analytics
AS
BEGIN

    SELECT
        admission_type,
        COUNT(*) AS total_admissions,
        SUM(billing_amount) AS total_revenue,
        AVG(billing_amount) AS avg_billing
    FROM fact_admissions
    GROUP BY admission_type
    ORDER BY total_revenue DESC;

END;

USE HealthCare;

------------------------------------------------------------
-- =========================================================
--                 STAR SCHEMA DESIGN
-- =========================================================
------------------------------------------------------------

------------------------------------------------------------
-- DROP TABLES IF EXISTS
------------------------------------------------------------

DROP TABLE IF EXISTS fact_healthcare;

DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_patient_star;
DROP TABLE IF EXISTS dim_doctor_star;
DROP TABLE IF EXISTS dim_hospital_star;
DROP TABLE IF EXISTS dim_condition_star;
DROP TABLE IF EXISTS dim_medication_star;
DROP TABLE IF EXISTS dim_insurance_star;

------------------------------------------------------------
-- =========================================================
--                 DIMENSION TABLES
-- =========================================================
------------------------------------------------------------

------------------------------------------------------------
-- 1. DIM PATIENT
------------------------------------------------------------

CREATE TABLE dim_patient_star (
    patient_key INT IDENTITY(1,1) PRIMARY KEY,
    patient_id INT,
    patient_name VARCHAR(150),
    age INT,
    gender VARCHAR(20),
    blood_type VARCHAR(10)
);

------------------------------------------------------------
-- 2. DIM DOCTOR
------------------------------------------------------------

CREATE TABLE dim_doctor_star (
    doctor_key INT IDENTITY(1,1) PRIMARY KEY,
    doctor_id INT,
    doctor_name VARCHAR(150)
);

------------------------------------------------------------
-- 3. DIM HOSPITAL
------------------------------------------------------------

CREATE TABLE dim_hospital_star (
    hospital_key INT IDENTITY(1,1) PRIMARY KEY,
    hospital_id INT,
    hospital_name VARCHAR(200)
);

------------------------------------------------------------
-- 4. DIM CONDITION
------------------------------------------------------------

CREATE TABLE dim_condition_star (
    condition_key INT IDENTITY(1,1) PRIMARY KEY,
    condition_id INT,
    condition_name VARCHAR(100)
);

------------------------------------------------------------
-- 5. DIM MEDICATION
------------------------------------------------------------

CREATE TABLE dim_medication_star (
    medication_key INT IDENTITY(1,1) PRIMARY KEY,
    medication_id INT,
    medication_name VARCHAR(100)
);

------------------------------------------------------------
-- 6. DIM INSURANCE
------------------------------------------------------------

CREATE TABLE dim_insurance_star (
    insurance_key INT IDENTITY(1,1) PRIMARY KEY,
    insurance_id INT,
    insurance_provider VARCHAR(100)
);

------------------------------------------------------------
-- 7. DIM DATE
------------------------------------------------------------

CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE,
    day_number INT,
    month_number INT,
    month_name VARCHAR(20),
    quarter_number INT,
    year_number INT,
    week_number INT,
    day_name VARCHAR(20)
);

------------------------------------------------------------
-- =========================================================
--                    FACT TABLE
-- =========================================================
------------------------------------------------------------

CREATE TABLE fact_healthcare (
    healthcare_fact_id INT IDENTITY(1,1) PRIMARY KEY,

    patient_key INT,
    doctor_key INT,
    hospital_key INT,
    condition_key INT,
    medication_key INT,
    insurance_key INT,
    admission_date_key INT,
    discharge_date_key INT,

    billing_amount DECIMAL(12,2),
    stay_duration INT,
    room_number INT,

    FOREIGN KEY (patient_key)
    REFERENCES dim_patient_star(patient_key),

    FOREIGN KEY (doctor_key)
    REFERENCES dim_doctor_star(doctor_key),

    FOREIGN KEY (hospital_key)
    REFERENCES dim_hospital_star(hospital_key),

    FOREIGN KEY (condition_key)
    REFERENCES dim_condition_star(condition_key),

    FOREIGN KEY (medication_key)
    REFERENCES dim_medication_star(medication_key),

    FOREIGN KEY (insurance_key)
    REFERENCES dim_insurance_star(insurance_key),

    FOREIGN KEY (admission_date_key)
    REFERENCES dim_date(date_key),

    FOREIGN KEY (discharge_date_key)
    REFERENCES dim_date(date_key)
);

------------------------------------------------------------
-- =========================================================
--              INSERT INTO DIMENSIONS
-- =========================================================
------------------------------------------------------------

------------------------------------------------------------
-- INSERT DIM PATIENT
------------------------------------------------------------

INSERT INTO dim_patient_star (
    patient_id,
    patient_name,
    age,
    gender,
    blood_type
)
SELECT
    patient_id,
    patient_name,
    age,
    gender,
    blood_type
FROM dim_patients;

------------------------------------------------------------
-- INSERT DIM DOCTOR
------------------------------------------------------------

INSERT INTO dim_doctor_star (
    doctor_id,
    doctor_name
)
SELECT
    doctor_id,
    doctor_name
FROM dim_doctors;

------------------------------------------------------------
-- INSERT DIM HOSPITAL
------------------------------------------------------------

INSERT INTO dim_hospital_star (
    hospital_id,
    hospital_name
)
SELECT
    hospital_id,
    hospital_name
FROM dim_hospitals;

------------------------------------------------------------
-- INSERT DIM CONDITION
------------------------------------------------------------

INSERT INTO dim_condition_star (
    condition_id,
    condition_name
)
SELECT
    condition_id,
    condition_name
FROM dim_conditions;

------------------------------------------------------------
-- INSERT DIM MEDICATION
------------------------------------------------------------

INSERT INTO dim_medication_star (
    medication_id,
    medication_name
)
SELECT
    medication_id,
    medication_name
FROM dim_medications;

------------------------------------------------------------
-- INSERT DIM INSURANCE
------------------------------------------------------------

INSERT INTO dim_insurance_star (
    insurance_id,
    insurance_provider
)
SELECT
    insurance_id,
    insurance_provider
FROM dim_insurance;

------------------------------------------------------------
-- =========================================================
--                INSERT INTO DIM DATE
-- =========================================================
------------------------------------------------------------

INSERT INTO dim_date (
    date_key,
    full_date,
    day_number,
    month_number,
    month_name,
    quarter_number,
    year_number,
    week_number,
    day_name
)
SELECT DISTINCT
    CAST(CONVERT(VARCHAR, admission_date, 112) AS INT) AS date_key,
    admission_date,
    DAY(admission_date),
    MONTH(admission_date),
    DATENAME(MONTH, admission_date),
    DATEPART(QUARTER, admission_date),
    YEAR(admission_date),
    DATEPART(WEEK, admission_date),
    DATENAME(WEEKDAY, admission_date)
FROM fact_admissions

UNION

SELECT DISTINCT
    CAST(CONVERT(VARCHAR, discharge_date, 112) AS INT) AS date_key,
    discharge_date,
    DAY(discharge_date),
    MONTH(discharge_date),
    DATENAME(MONTH, discharge_date),
    DATEPART(QUARTER, discharge_date),
    YEAR(discharge_date),
    DATEPART(WEEK, discharge_date),
    DATENAME(WEEKDAY, discharge_date)
FROM fact_admissions;

------------------------------------------------------------
-- =========================================================
--           INSERT INTO FACT HEALTHCARE
-- =========================================================
------------------------------------------------------------

INSERT INTO fact_healthcare (
    patient_key,
    doctor_key,
    hospital_key,
    condition_key,
    medication_key,
    insurance_key,
    admission_date_key,
    discharge_date_key,
    billing_amount,
    stay_duration,
    room_number
)
SELECT
    dps.patient_key,
    dds.doctor_key,
    dhs.hospital_key,
    dcs.condition_key,
    dms.medication_key,
    dis.insurance_key,

    CAST(CONVERT(VARCHAR, fa.admission_date, 112) AS INT),

    CAST(CONVERT(VARCHAR, fa.discharge_date, 112) AS INT),

    fa.billing_amount,

    DATEDIFF(DAY, fa.admission_date, fa.discharge_date)
        AS stay_duration,

    fa.room_number

FROM fact_admissions fa

JOIN dim_patient_star dps
ON fa.patient_id = dps.patient_id

JOIN dim_doctor_star dds
ON fa.doctor_id = dds.doctor_id

JOIN dim_hospital_star dhs
ON fa.hospital_id = dhs.hospital_id

JOIN dim_insurance_star dis
ON fa.insurance_id = dis.insurance_id

JOIN bridge_patient_condition bpc
ON fa.patient_id = bpc.patient_id

JOIN dim_condition_star dcs
ON bpc.condition_id = dcs.condition_id

JOIN bridge_condition_medication bcm
ON bpc.condition_id = bcm.condition_id

JOIN dim_medication_star dms
ON bcm.medication_id = dms.medication_id;

------------------------------------------------------------
-- =========================================================
--                 VERIFY COUNTS
-- =========================================================
------------------------------------------------------------

SELECT COUNT(*) AS patient_dimension_count
FROM dim_patient_star;

SELECT COUNT(*) AS doctor_dimension_count
FROM dim_doctor_star;

SELECT COUNT(*) AS hospital_dimension_count
FROM dim_hospital_star;

SELECT COUNT(*) AS condition_dimension_count
FROM dim_condition_star;

SELECT COUNT(*) AS medication_dimension_count
FROM dim_medication_star;

SELECT COUNT(*) AS insurance_dimension_count
FROM dim_insurance_star;

SELECT COUNT(*) AS date_dimension_count
FROM dim_date;

SELECT COUNT(*) AS fact_healthcare_count
FROM fact_healthcare;