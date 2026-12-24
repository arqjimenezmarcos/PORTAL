-- Cambia TU_CORREO@ejemplo.com (aparece 2 veces) por el correo con el que vas a subir proyectos.
create table public.projects (
  id text primary key,
  data jsonb not null,
  created_at timestamptz not null default now()
);
alter table public.projects enable row level security;
create policy "ver proyectos" on public.projects for select using (true);
create policy "solo autor crea" on public.projects for insert to authenticated
  with check ((auth.jwt() ->> 'email') = 'TU_CORREO@ejemplo.com');

insert into storage.buckets (id, name, public) values ('proyectos', 'proyectos', true);
create policy "solo autor sube" on storage.objects for insert to authenticated
  with check (bucket_id = 'proyectos' and (auth.jwt() ->> 'email') = 'TU_CORREO@ejemplo.com');
