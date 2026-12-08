import { useEffect, useState } from 'react';
import { supabase } from '../lib/supabase';

// Reads with the signed-in admin's own session. The database decides what an admin may see
// (public.is_admin() in the row level security policies), not this page.
export default function Admin() {
  const [rows, setRows] = useState<any[]>([]);
  useEffect(() => {
    supabase.from('quotes').select('*, profiles(email)').then(({ data }) => setRows(data ?? []));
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
