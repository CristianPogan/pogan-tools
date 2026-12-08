import { useEffect, useState } from 'react';
import { Link, Route, Routes } from 'react-router-dom';
import { supabase } from './lib/supabase';
import Quotes from './pages/Quotes';
import Admin from './pages/Admin';

export default function App() {
  const [role, setRole] = useState<string | null>(null);

  useEffect(() => {
    supabase.auth.getUser().then(async ({ data }) => {
      console.log('signed in user', data.user);
      if (!data.user) return;
      const { data: profile } = await supabase.from('profiles').select('role').eq('id', data.user.id).single();
      setRole(profile?.role ?? null);
    });
  }, []);

  return (
    <main>
      <nav>
        <Link to="/">Quotes</Link>
        {role === 'admin' && <Link to="/admin">Admin</Link>}
      </nav>
      <Routes>
        <Route path="/" element={<Quotes />} />
        <Route path="/admin" element={role === 'admin' ? <Admin /> : <p>Not allowed.</p>} />
      </Routes>
    </main>
  );
}
