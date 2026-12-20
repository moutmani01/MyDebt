-- Run once in Supabase SQL Editor. Auth users are managed by Supabase itself.
-- Existing databases created before 2026-12-20: apply supabase/migrations/20261220_security_hardening.sql instead.
create table public.contacts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  name text not null check (char_length(trim(name)) > 0),
  type text not null check (type in ('person','company')) default 'person',
  phone text, email text, notes text,
  created_at timestamptz not null default now(),
  constraint contacts_id_user_id_key unique (id, user_id),
  constraint contacts_name_len  check (char_length(name) <= 200),
  constraint contacts_phone_len check (char_length(phone) <= 50),
  constraint contacts_email_len check (char_length(email) <= 320),
  constraint contacts_notes_len check (char_length(notes) <= 2000)
);
create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade default auth.uid(),
  contact_id uuid not null,
  type text not null check (type in ('debit','credit')),
  amount numeric(12,2) not null check (amount > 0),
  date date not null default current_date,
  note text,
  created_at timestamptz not null default now(),
  -- A transaction can only reference a contact owned by the same user.
  constraint transactions_contact_owner_fkey foreign key (contact_id, user_id)
    references public.contacts(id, user_id) on delete cascade,
  constraint transactions_note_len check (char_length(note) <= 500)
);
create index contacts_user_name_idx on public.contacts(user_id, name);
create index transactions_user_contact_date_idx on public.transactions(user_id, contact_id, date desc);
alter table public.contacts enable row level security;
alter table public.transactions enable row level security;
create policy "Users manage their contacts" on public.contacts for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users manage their transactions" on public.transactions for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
-- Signed-out visitors get no table privileges; RLS is then a second layer, not the only one.
revoke all on public.contacts, public.transactions from anon;
