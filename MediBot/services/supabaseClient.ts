
import { createClient } from '@supabase/supabase-js';

// Use Vite env vars (import.meta.env) which start with VITE_
const envUrl = (import.meta as any).env?.VITE_SUPABASE_URL;
const envAnonKey = (import.meta as any).env?.VITE_SUPABASE_ANON_KEY;

// Fallback to hardcoded defaults if environment variables are not provided.
const supabaseUrl = envUrl || 'https://cgvmcmhpdhyxobjoikmz.supabase.co';
const supabaseAnonKey = envAnonKey || 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNndm1jbWhwZGh5eG9iam9pa216Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzA2Mzk4ODUsImV4cCI6MjA4NjIxNTg4NX0.P4NT-YIGcV7ajH-vfguPFS2pKPyrM3nOHYF1wjq2q-Q';

if (!supabaseUrl || !supabaseAnonKey) {
  console.error("Supabase configuration is missing. Ensure VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY are set.");
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
