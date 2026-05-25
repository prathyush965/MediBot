-- Table for confirmed appointments
CREATE TABLE appointments (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  patient_id UUID NOT NULL, -- References the patients tabe
  doctor_name TEXT NOT NULL,
  hospital_name TEXT NOT NULL,
  type TEXT NOT NULL, -- e.g., 'GENERAL CHECKUP', 'THERAPY SESSION'
  date TEXT NOT NULL, -- Storing as string for now to match frontend 'TODAY', '10 FEB', or ISO date
  time TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'SCHEDULED', -- 'CONFIRMED', 'SCHEDULED', 'COMPLETED', 'CANCELLED'
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table for requested appointments by patients
CREATE TABLE appointment_requests (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  patient_id UUID NOT NULL,
  request_type TEXT NOT NULL, -- e.g. 'General Checkup'
  preferred_date TEXT, -- User might enter 'Next Monday' or specific date
  preferred_time TEXT, -- 'Morning', 'Afternoon' or specific time
  reason TEXT,
  status TEXT NOT NULL DEFAULT 'PENDING', -- 'PENDING', 'APPROVED', 'REJECTED'
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS (Row Level Security) - Optional but recommended (assuming policies will be added later or open for now)
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointment_requests ENABLE ROW LEVEL SECURITY;

-- Policies (Simplified for development: public access or anon access)
CREATE POLICY "Public select appointments" ON appointments FOR SELECT USING (true);
CREATE POLICY "Public insert appointments" ON appointments FOR INSERT WITH CHECK (true);

CREATE POLICY "Public select requests" ON appointment_requests FOR SELECT USING (true);
CREATE POLICY "Public insert requests" ON appointment_requests FOR INSERT WITH CHECK (true);
