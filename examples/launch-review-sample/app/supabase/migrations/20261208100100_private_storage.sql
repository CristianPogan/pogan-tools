-- Fix 3 (checks 5 and 12): signed quotes are private files, limited in size and type,
-- and only the quote's owner can upload or read them.

-- A public bucket serves every file to anyone who has (or guesses) the link, whatever the policies say.
update storage.buckets
   set public = false,
       file_size_limit = 10485760,                                   -- 10 MB
       allowed_mime_types = array['application/pdf', 'image/jpeg', 'image/png']
 where id = 'signed-quotes';

-- Files live under <quote id>/<file name>. The folder must be a quote the user owns.
drop policy "Anyone can upload signed quotes" on storage.objects;
create policy "Upload to own quotes" on storage.objects for insert to authenticated
  with check (
    bucket_id = 'signed-quotes'
    and exists (select 1 from public.quotes q
                 where q.id::text = (storage.foldername(name))[1] and q.owner_id = auth.uid())
  );
create policy "Read own signed quotes, admins read all" on storage.objects for select to authenticated
  using (
    bucket_id = 'signed-quotes'
    and (public.is_admin()
         or exists (select 1 from public.quotes q
                     where q.id::text = (storage.foldername(name))[1] and q.owner_id = auth.uid()))
  );
