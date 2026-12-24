-- Profil jedes Läufers. Die Anmeldedaten (E-Mail, Passwort) verwaltet Supabase
-- in auth.users, hier stehen nur die Daten, die RaceUp selbst braucht.
create table public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  first_name text not null default '' check (char_length(first_name) <= 50),
  last_name text check (char_length(last_name) <= 50),
  -- Land für die nationalen Ligen, zweistelliger ISO-Code (z. B. DE, AT, CH).
  country_code text check (country_code ~ '^[A-Z]{2}$'),
  -- Hinweis auf das automatische Lauftracking nach der Registrierung.
  has_tracking_hint_seen boolean not null default false,
  created_at timestamptz not null default now()
);

comment on table public.users is 'Profile der Läufer, 1:1 zu auth.users.';

-- Jeder Benutzer sieht und bearbeitet nur sein eigenes Profil. Angelegt werden
-- Profile ausschließlich über den Trigger, gelöscht über auth.users.
alter table public.users enable row level security;

create policy "Benutzer sehen ihr eigenes Profil"
  on public.users for select
  to authenticated
  using ((select auth.uid()) = id);

create policy "Benutzer bearbeiten ihr eigenes Profil"
  on public.users for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

revoke all on table public.users from anon, authenticated;
grant select on table public.users to authenticated;
grant update (first_name, last_name, country_code, has_tracking_hint_seen)
  on table public.users to authenticated;

-- Legt bei jeder Registrierung automatisch das passende Profil an.
-- Die Eingaben werden bereinigt, denn ein Fehler im Trigger würde die ganze
-- Registrierung abbrechen. Bei Google kommen die Namen von Google.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  metadata jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  full_name text := trim(coalesce(metadata ->> 'full_name', metadata ->> 'name', ''));
  country text := upper(trim(coalesce(metadata ->> 'country_code', '')));
begin
  insert into public.users (id, first_name, last_name, country_code)
  values (
    new.id,
    left(coalesce(
      nullif(trim(metadata ->> 'first_name'), ''),
      nullif(trim(metadata ->> 'given_name'), ''),
      split_part(full_name, ' ', 1)
    ), 50),
    left(coalesce(
      nullif(trim(metadata ->> 'last_name'), ''),
      nullif(trim(metadata ->> 'family_name'), ''),
      nullif(trim(substr(full_name, length(split_part(full_name, ' ', 1)) + 1)), '')
    ), 50),
    case when country ~ '^[A-Z]{2}$' then country end
  );
  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
