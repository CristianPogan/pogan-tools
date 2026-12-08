import { supabase } from './supabase';

export type Draft = { id: string; greeting: string; lines: { item: string; amount: number }[]; total: number };

// The AI call runs on the server (supabase/functions/draft-quote). The browser never holds an AI key.
export async function draftQuote(job: string, customerName: string, customerEmail: string): Promise<Draft> {
  const { data, error } = await supabase.functions.invoke('draft-quote', { body: { job, customerName, customerEmail } });
  if (error) throw error;
  return data as Draft;
}
