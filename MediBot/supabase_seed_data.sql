-- ============================================
-- STEP 1: Create Sample Patients First
-- ============================================

INSERT INTO patients (name, age, gender, phone_number, illness, hospital, address, unique_code)
VALUES 
(
  'John Doe',
  35,
  'Male',
  '9876543210',
  'Hypertension',
  'Apollo Hospital',
  '123 Main St, Chennai',
  'JOHN_UNIQUE_001'
),
(
  'Sarah Smith',
  28,
  'Female',
  '9123456789',
  'Diabetes Type 2',
  'SRM Global Hospitals',
  '456 Park Ave, Chennai',
  'SARAH_UNIQUE_002'
),
(
  'Ram Patel',
  45,
  'Male',
  '9988776655',
  'Heart Condition',
  'Fortis Hospital',
  '789 Oak Lane, Chennai',
  'RAM_UNIQUE_003'
);

-- ============================================
-- STEP 2: Get Patient IDs and Store Them
-- ============================================

-- Note: We'll use a CTE to grab the IDs dynamically
-- This way you don't need to manually copy-paste UUIDs

WITH patient_ids AS (
  SELECT id FROM patients WHERE unique_code = 'JOHN_UNIQUE_001' LIMIT 1
)

-- ============================================
-- STEP 3: Insert Appointments (COMPLETED)
-- ============================================

INSERT INTO appointments (patient_id, doctor_name, hospital_name, type, date, time, status)
SELECT 
  (SELECT id FROM patients WHERE unique_code = 'JOHN_UNIQUE_001' LIMIT 1),
  'Dr. Sarah Kline',
  'Apollo Hospital',
  'Routine Checkup',
  '20 JAN',
  '10:00 AM',
  'COMPLETED';

-- ============================================
-- STEP 4: Insert Appointment Requests (PENDING)
-- ============================================

INSERT INTO appointment_requests (patient_id, request_type, preferred_date, preferred_time, reason, status)
SELECT
  (SELECT id FROM patients WHERE unique_code = 'JOHN_UNIQUE_001' LIMIT 1),
  'Specialist Consultation',
  'Next Wednesday',
  'Evening',
  'Seeking second opinion for hypertension management',
  'PENDING';

-- ============================================
-- STEP 5: Insert Future Appointments (SCHEDULED)
-- ============================================

INSERT INTO appointments (patient_id, doctor_name, hospital_name, type, date, time, status)
SELECT
  (SELECT id FROM patients WHERE unique_code = 'JOHN_UNIQUE_001' LIMIT 1),
  'Dr. AI Sensei',
  'Apollo Hospital',
  'Therapy Session',
  '15 FEB',
  '02:00 PM',
  'SCHEDULED';

-- More appointments for Sarah
INSERT INTO appointments (patient_id, doctor_name, hospital_name, type, date, time, status)
SELECT
  (SELECT id FROM patients WHERE unique_code = 'SARAH_UNIQUE_002' LIMIT 1),
  'Dr. Priya Sharma',
  'SRM Global Hospitals',
  'Diabetes Checkup',
  '12 FEB',
  '09:00 AM',
  'SCHEDULED';

-- More appointments for Ram
INSERT INTO appointments (patient_id, doctor_name, hospital_name, type, date, time, status)
SELECT
  (SELECT id FROM patients WHERE unique_code = 'RAM_UNIQUE_003' LIMIT 1),
  'Dr. Arjun Kapoor',
  'Fortis Hospital',
  'Cardiology Consultation',
  '14 FEB',
  '03:30 PM',
  'SCHEDULED';
