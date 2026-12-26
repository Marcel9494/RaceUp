-- Speichert statt Vor- und Nachname nur noch einen gemeinsamen Namen.
-- Vorhandene Nachnamen werden vor dem Entfernen der Spalte übernommen.
alter table public.users rename column first_name to name;

update public.users
set name = left(trim(concat_ws(' ', name, last_name)), 50)
where last_name is not null;

alter table public.users drop column last_name;
alter table public.users rename constraint users_first_name_check to users_name_check;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  metadata jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  user_locale text := replace(trim(coalesce(metadata ->> 'locale', '')), '-', '_');
begin
  insert into public.users (id, name, locale)
  values (
    new.id,
    -- Aus der Registrierung oder von Google. Gäste haben keinen Namen.
    left(coalesce(
      nullif(trim(metadata ->> 'name'), ''),
      nullif(trim(metadata ->> 'full_name'), ''),
      ''
    ), 50),
    case when user_locale ~ '^[a-z]{2,3}(_[A-Z]{2})?$' then user_locale end
  );
  return new;
end;
$$;
