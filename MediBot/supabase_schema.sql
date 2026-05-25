
-- Clean start: Drop existing tables to ensure new schema consistency
DROP TABLE IF EXISTS medical_records;
DROP TABLE IF EXISTS locations;
DROP TABLE IF EXISTS attenders;
DROP TABLE IF EXISTS patients;

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Patients Table: Stores core data and current live location
CREATE TABLE patients (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    age INTEGER,
    gender TEXT,
    phone_number TEXT,
    illness TEXT,
    hospital TEXT,
    address TEXT,
    unique_code TEXT UNIQUE NOT NULL,
    current_lat DOUBLE PRECISION,
    current_lng DOUBLE PRECISION,
    location_last_updated TIMESTAMPTZ,
    emergency_contacts JSONB DEFAULT '[]'::jsonb, -- New column for emergency contacts
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Attenders Table: Linked to patients
CREATE TABLE attenders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    age INTEGER,
    gender TEXT,
    phone_number TEXT,
    relationship_with_patient TEXT,
    address TEXT,
    patient_id UUID REFERENCES patients(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Locations History: To store tracking history every 5 minutes
CREATE TABLE locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id UUID REFERENCES patients(id) ON DELETE CASCADE,
    lat DOUBLE PRECISION NOT NULL,
    lng DOUBLE PRECISION NOT NULL,
    recorded_at TIMESTAMPTZ DEFAULT now()
);

-- Medical Records Table
CREATE TABLE medical_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    patient_id UUID REFERENCES patients(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    file_url TEXT,
    uploaded_at TIMESTAMPTZ DEFAULT now(),
    uploaded_by TEXT NOT NULL, -- 'PATIENT' or 'ATTENDER'
    is_permanent BOOLEAN DEFAULT false,
    expires_at DATE
);

-- Row Level Security (Open for prototype)
ALTER TABLE patients ENABLE ROW LEVEL SECURITY;
ALTER TABLE attenders ENABLE ROW LEVEL SECURITY;
ALTER TABLE locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE medical_records ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow public read/write for demo" ON patients FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow public read/write for demo" ON attenders FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow public read/write for demo" ON locations FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow public read/write for demo" ON medical_records FOR ALL USING (true) WITH CHECK (true);
