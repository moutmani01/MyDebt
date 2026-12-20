-- Security hardening for an EXISTING Tabs database (2026-12-20).
-- New installs: just run supabase/schema.sql, which already includes all of this.
--
-- How to apply: Supabase dashboard → SQL Editor → paste this whole file → Run.
-- It runs in one transaction: if any step fails, nothing is changed.
-- The app code does not depend on it, so it can be applied before or after deploy.
--
-- ROLLBACK (paste in SQL Editor if you ever need to undo):
--   alter table public.transactions drop constraint transactions_contact_owner_fkey;
--   alter table public.transactions add constraint transactions_contact_id_fkey
--     foreign key (contact_id) references public.contacts(id) on delete cascade;
--   alter table public.contacts drop constraint contacts_id_user_id_key;
--   alter table public.contacts drop constraint contacts_name_len, drop constraint contacts_phone_len,
--     drop constraint contacts_email_len, drop constraint contacts_notes_len;
--   alter table public.transactions drop constraint transactions_note_len;
--   grant all on public.contacts, public.transactions to anon;

-- 0. Pre-checks. Run these two SELECTs on their own first; both should return 0.
--    (a) transactions whose contact belongs to a different user (would block step 1):
--        select count(*) from public.transactions t join public.contacts c on c.id = t.contact_id where c.user_id <> t.user_id;
--    (b) rows longer than the new limits (would block step 3):
--        select (select count(*) from public.contacts where char_length(name) > 200 or char_length(coalesce(phone,'')) > 50
--                  or char_length(coalesce(email,'')) > 320 or char_length(coalesce(notes,'')) > 2000)
--             + (select count(*) from public.transactions where char_length(coalesce(note,'')) > 500);

begin;

-- 1. A transaction may only point at a contact owned by the same user.
--    Before: FK on contact_id alone, so user A could attach rows to user B's contact (if A knew its UUID).
alter table public.contacts add constraint contacts_id_user_id_key unique (id, user_id);
alter table public.transactions drop constraint if exists transactions_contact_id_fkey;
alter table public.transactions add constraint transactions_contact_owner_fkey
  foreign key (contact_id, user_id) references public.contacts(id, user_id) on delete cascade;

-- 2. Signed-out visitors (role anon) get no table privileges at all. RLS already blocked them;
--    this is a second lock in case a policy is ever changed by mistake.
revoke all on public.contacts, public.transactions from anon;

-- 3. Server-side length limits (the client can be bypassed; the database cannot).
alter table public.contacts
  add constraint contacts_name_len  check (char_length(name) <= 200),
  add constraint contacts_phone_len check (char_length(phone) <= 50),
  add constraint contacts_email_len check (char_length(email) <= 320),
  add constraint contacts_notes_len check (char_length(notes) <= 2000);
alter table public.transactions
  add constraint transactions_note_len check (char_length(note) <= 500);

commit;

-- 4. Verify (both rows should show rowsecurity = true):
--    select tablename, rowsecurity from pg_tables where schemaname = 'public';
