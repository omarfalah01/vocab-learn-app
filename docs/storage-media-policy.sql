-- Run this in Supabase Dashboard → SQL Editor.
--
-- Public buckets serve files publicly by default (anyone can GET/download),
-- but that does NOT grant upload/delete rights — those still go through RLS
-- on storage.objects like any other table. Without these policies, even a
-- signed-in admin gets "new row violates row-level security policy" on upload.
--
-- This mirrors how the rest of the admin dashboard is gated: only accounts
-- with profiles.is_admin = true may write; anyone may read (since the bucket
-- is public and the app needs to play the files back for all users).

-- Anyone can read/download files in the media bucket (matches the bucket's
-- own "public" setting, but storage.objects still needs its own read policy).
create policy "media is publicly readable"
on storage.objects for select
using (bucket_id = 'media');

-- Only admins can upload new files.
create policy "admins can upload media"
on storage.objects for insert
with check (
  bucket_id = 'media'
  and exists (
    select 1 from public.profiles
    where profiles.id = auth.uid() and profiles.is_admin = true
  )
);

-- Only admins can overwrite/replace files.
create policy "admins can update media"
on storage.objects for update
using (
  bucket_id = 'media'
  and exists (
    select 1 from public.profiles
    where profiles.id = auth.uid() and profiles.is_admin = true
  )
);

-- Only admins can delete files (used when replacing an upload in the word form).
create policy "admins can delete media"
on storage.objects for delete
using (
  bucket_id = 'media'
  and exists (
    select 1 from public.profiles
    where profiles.id = auth.uid() and profiles.is_admin = true
  )
);
