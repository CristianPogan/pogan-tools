import { useEffect, useState } from 'react';
import { supabaseAdmin } from '../lib/supabaseAdmin';

export default function Admin() {
  const [rows, setRows] = useState<any[]>([]);
  useEffect(() => {
    supabaseAdmin.from('quotes').select('*, profiles(email)').then(({ data }) => setRows(data ?? []));
  }, []);
  return (
    <section>
      <h1>All quotes</h1>
      <table>
        <tbody>
          {rows.map((r) => (<tr key={r.id}><td>{r.profiles?.email}</td><td>{r.customer_name}</td><td>{r.total}</td></tr>))}
        </tbody>
      </table>
    </section>
  );
}
