-- Speichert statt nur des Landes die Sprache und das Land des Benutzers:
-- Sprache nach ISO 639, Land nach ISO 3166-1, z. B. de_DE, de_AT oder de_CH.
-- Das Land kann fehlen, wenn das Gerät keines meldet (z. B. nur de).
alter table public.users drop constraint users_country_code_check;
alter table public.users rename column country_code to locale;

-- Bisherige Einträge enthalten nur das Land. Für die deutschsprachigen Länder
-- wird Deutsch ergänzt, alle anderen trägt die App beim nächsten Start nach.
update public.users
set locale = case when locale in ('DE', 'AT', 'CH', 'LI') then 'de_' || locale end
where locale is not null;

alter table public.users
  add constraint users_locale_check check (locale ~ '^[a-z]{2,3}(_[A-Z]{2})?$');

comment on column public.users.locale is
  'Sprache (ISO 639) und Land (ISO 3166-1), z. B. de_AT. Das Land bestimmt die nationale Liga.';

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  metadata jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
  full_name text := trim(coalesce(metadata ->> 'full_name', metadata ->> 'name', ''));
  user_locale text := replace(trim(coalesce(metadata ->> 'locale', '')), '-', '_');
begin
  insert into public.users (id, first_name, last_name, locale)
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
    case when user_locale ~ '^[a-z]{2,3}(_[A-Z]{2})?$' then user_locale end
  );
  return new;
end;
$$;
