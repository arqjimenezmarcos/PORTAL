-- Cambia TU_CORREO@ejemplo.com (en la función) por tu correo. Se puede ejecutar varias veces.
create table if not exists public.projects (
  id text primary key, data jsonb not null, created_at timestamptz not null default now());
alter table public.projects enable row level security;
grant select on public.projects to anon, authenticated;
grant insert, update, delete on public.projects to authenticated;

create or replace function public.es_autor() returns boolean language sql stable
as $$ select (auth.jwt() ->> 'email') = 'TU_CORREO@ejemplo.com' $$;

drop policy if exists "ver proyectos" on public.projects;
drop policy if exists "solo autor crea" on public.projects;
drop policy if exists "solo autor edita" on public.projects;
drop policy if exists "solo autor borra" on public.projects;
create policy "ver proyectos" on public.projects for select using (true);
create policy "solo autor crea" on public.projects for insert to authenticated with check (public.es_autor());
create policy "solo autor edita" on public.projects for update to authenticated using (public.es_autor()) with check (public.es_autor());
create policy "solo autor borra" on public.projects for delete to authenticated using (public.es_autor());

insert into storage.buckets (id, name, public) values ('proyectos', 'proyectos', true) on conflict (id) do nothing;
drop policy if exists "solo autor sube" on storage.objects;
create policy "solo autor sube" on storage.objects for insert to authenticated
  with check (bucket_id = 'proyectos' and public.es_autor());
