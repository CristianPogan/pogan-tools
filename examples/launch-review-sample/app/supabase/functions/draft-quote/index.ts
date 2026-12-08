// Supabase Edge Function: POST /functions/v1/draft-quote
// Secrets (set with `supabase secrets set`, never in git): OPENAI_API_KEY, ALLOWED_ORIGIN, AI_DAILY_LIMIT.
// SUPABASE_URL and SUPABASE_ANON_KEY are provided by Supabase.
import { createClient } from 'npm:@supabase/supabase-js@2';
import { handle, type Message } from './handler.ts';

Deno.serve((req) => {
  // A client that acts as the signed-in user, so row level security applies (check 6: no service-role key here).
  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_ANON_KEY')!, {
    global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } },
  });
  return handle(req, {
    allowedOrigin: Deno.env.get('ALLOWED_ORIGIN') ?? '',
    dailyLimit: Number(Deno.env.get('AI_DAILY_LIMIT') ?? '20'),
    getUser: async (token) => {
      const { data } = await db.auth.getUser(token);
      return data.user ? { id: data.user.id } : null;
    },
    countToday: async (userId) => {
      const since = new Date(); since.setUTCHours(0, 0, 0, 0);
      const { count } = await db.from('ai_usage').select('*', { count: 'exact', head: true })
        .eq('user_id', userId).gte('created_at', since.toISOString());
      return count ?? 0;
    },
    callModel: async (messages: Message[], maxTokens: number) => {
      const res = await fetch('https://api.openai.com/v1/chat/completions', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${Deno.env.get('OPENAI_API_KEY')}` },
        body: JSON.stringify({ model: 'gpt-4o-mini', messages, max_tokens: maxTokens, response_format: { type: 'json_object' } }),
      });
      if (!res.ok) throw new Error(`model call failed: ${res.status}`);
      const data = await res.json();
      await db.from('ai_usage').insert({ tokens: data.usage?.total_tokens ?? null });
      return data.choices?.[0]?.message?.content ?? '';
    },
    saveQuote: async (row) => {
      const { data, error } = await db.from('quotes').insert(row).select('id').single();
      if (error) throw error;
      return data.id;
    },
  });
});
