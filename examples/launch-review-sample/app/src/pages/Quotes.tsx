import { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';
import { draftQuote } from '../lib/ai';

type Quote = { id: string; customer_name: string; customer_email: string; job: string; body_html: string; total: number };

export default function Quotes() {
  const [quotes, setQuotes] = useState<Quote[]>([]);
  const [job, setJob] = useState('');
  const [customer, setCustomer] = useState('');
  const [email, setEmail] = useState('');

  const load = () => supabase.from('quotes').select('*').then(({ data }) => setQuotes(data ?? []));
  useEffect(() => { load(); }, []);

  async function create() {
    const body_html = await draftQuote(job, customer);
    const quote = { customer_name: customer, customer_email: email, job, body_html, total: 0 };
    console.log('saving quote', quote);
    await supabase.from('quotes').insert(quote);
    load();
  }

  async function uploadSigned(id: string, file: File) {
    await supabase.storage.from('signed-quotes').upload(`${id}/${file.name}`, file);
  }

  return (
    <section>
      <h1>Quotes</h1>
      <input placeholder="Customer" value={customer} onChange={(e) => setCustomer(e.target.value)} />
      <input placeholder="Customer email" value={email} onChange={(e) => setEmail(e.target.value)} />
      <textarea placeholder="Describe the job" value={job} onChange={(e) => setJob(e.target.value)} />
      <button onClick={create}>Draft quote with AI</button>
      {quotes.map((q) => (
        <article key={q.id}>
          <h2>{q.customer_name}</h2>
          <div dangerouslySetInnerHTML={{ __html: q.body_html }} />
          <input type="file" onChange={(e) => e.target.files && uploadSigned(q.id, e.target.files[0])} />
        </article>
      ))}
    </section>
  );
}
