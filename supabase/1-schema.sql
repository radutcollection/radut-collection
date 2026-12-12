-- RĂDUȚ Collection: database schema (run once, in Supabase > SQL Editor)

create table if not exists public.docs (
  path text primary key,
  coll text generated always as (split_part(path, '/', 1)) stored,
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
create index if not exists docs_coll_idx on public.docs (coll);

create table if not exists public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);

alter table public.docs enable row level security;
alter table public.admins enable row level security;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.admins where user_id = auth.uid()) $$;

drop policy if exists docs_read on public.docs;
drop policy if exists docs_insert on public.docs;
drop policy if exists docs_update on public.docs;
drop policy if exists docs_delete on public.docs;
create policy docs_read   on public.docs for select using (coll in ('cameras','brands','settings') or public.is_admin());
create policy docs_insert on public.docs for insert with check (public.is_admin());
create policy docs_update on public.docs for update using (public.is_admin()) with check (public.is_admin());
create policy docs_delete on public.docs for delete using (public.is_admin());

-- visitors send contact messages and error reports through this function only
create or replace function public.submit_item(kind text, item jsonb)
returns void language plpgsql security definer set search_path = public
as $$
begin
  if kind not in ('messages','reports') then raise exception 'invalid kind'; end if;
  if item is null or jsonb_typeof(item) <> 'object' or pg_column_size(item) > 10000 then raise exception 'invalid item'; end if;
  insert into public.docs (path, data)
  values (kind || '/' || gen_random_uuid(), jsonb_build_object('items', jsonb_build_array(item)));
end $$;

grant usage on schema public to anon, authenticated;
grant select on public.docs to anon, authenticated;
grant insert, update, delete on public.docs to authenticated;
grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.submit_item(text, jsonb) to anon, authenticated;

-- photo storage (public read, admin upload/delete)
insert into storage.buckets (id, name, public) values ('photos', 'photos', true)
on conflict (id) do update set public = true;

drop policy if exists photos_admin_insert on storage.objects;
drop policy if exists photos_admin_update on storage.objects;
drop policy if exists photos_admin_delete on storage.objects;
create policy photos_admin_insert on storage.objects for insert to authenticated with check (bucket_id = 'photos' and public.is_admin());
create policy photos_admin_update on storage.objects for update to authenticated using (bucket_id = 'photos' and public.is_admin());
create policy photos_admin_delete on storage.objects for delete to authenticated using (bucket_id = 'photos' and public.is_admin());
