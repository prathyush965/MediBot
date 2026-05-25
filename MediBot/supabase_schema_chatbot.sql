-- Chatbot Conversations Table
-- Stores all patient-therapist chat interactions for history and persistence

-- Step 1: Drop existing table if it exists (safe approach for migrations)
DROP TABLE IF EXISTS chatbot_conversations CASCADE;

-- Step 2: Create the table
CREATE TABLE chatbot_conversations (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  patient_id UUID NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  user_message TEXT NOT NULL,
  bot_response TEXT NOT NULL,
  conversation_type TEXT DEFAULT 'mental_support',
  message_tokens INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Step 3: Enable Row Level Security
ALTER TABLE chatbot_conversations ENABLE ROW LEVEL SECURITY;

-- Step 4: Create RLS Policies (open for testing)
CREATE POLICY "Users can view all conversations" 
  ON chatbot_conversations 
  FOR SELECT 
  USING (true);

CREATE POLICY "Users can insert conversations" 
  ON chatbot_conversations 
  FOR INSERT 
  WITH CHECK (true);

CREATE POLICY "Users can update conversations" 
  ON chatbot_conversations 
  FOR UPDATE 
  USING (true);

-- Step 5: Create indexes for performance
CREATE INDEX idx_chatbot_patient_id ON chatbot_conversations(patient_id);
CREATE INDEX idx_chatbot_created_at ON chatbot_conversations(created_at DESC);
