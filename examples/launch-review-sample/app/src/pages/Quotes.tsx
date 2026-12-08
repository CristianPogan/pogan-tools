import { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import { draftQuote } from '../lib/ai';

type Line = { item: string; amount: number };
type Quote = { id: string; customer_name: string; greeting: string | null; lines: Line[] | null; total: number };

export default function Quotes() {
  const [quotes, setQuotes] = useState<Quote[]>([]);
  const [job, setJob] = useState('');
  const [customer, setCustomer] = useState('');
  const [email, setEmail] = useState('');
  const [error, setError] = useState('');

  const load = () => supabase.from('quotes').select('id, customer_name, greeting, lines, total')
    .order('created_at', { ascending: false }).then(({ data }) => setQuotes(data ?? []));
  useEffect(() => { load(); }, []);

  async function create() {
    setError('');
    try { await draftQuote(job, customer, email); load(); } catch { setError('The draft failed. Try again in a moment.'); }
  }

  async function uploadSigned(id: string, file: File) {
    const { error } = await supabase.storage.from('signed-quotes').upload(`${id}/${file.name}`, file);
    if (error) setError(error.message);
  }

  async function openSigned(id: string) {
    const { data } = await supabase.storage.from('signed-quotes').list(id);
    if (!data?.length) return;
    const { data: link } = await supabase.storage.from('signed-quotes').createSignedUrl(`${id}/${data[0].name}`, 60);
    if (link) window.open(link.signedUrl, '_blank', 'noopener');
  }

  return (
    <section>
      <h1>Quotes</h1>
      <input placeholder="Customer" value={customer} onChange={(e) => setCustomer(e.target.value)} />
      <input placeholder="Customer email" value={email} onChange={(e) => setEmail(e.target.value)} />
      <textarea placeholder="Describe the job" value={job} onChange={(e) => setJob(e.target.value)} />
      <button onClick={create}>Draft quote with AI</button>
      {error && <p role="alert">{error}</p>}
      {quotes.map((q) => (
        <article key={q.id}>
          <h2>{q.customer_name}</h2>
          {/* Rendered as text: React escapes it, so nothing the model writes can run in the browser. */}
          <p>{q.greeting}</p>
          <ul>{(q.lines ?? []).map((l, i) => <li key={i}>{l.item}: ${l.amount}</li>)}</ul>
          <p>Total: ${q.total}</p>
          <input type="file" accept="application/pdf,image/jpeg,image/png" onChange={(e) => e.target.files && uploadSigned(q.id, e.target.files[0])} />
          <button onClick={() => openSigned(q.id)}>View signed copy</button>
        </article>
      ))}
    </section>
  );
}
