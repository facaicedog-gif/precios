-- ¿Dónde está más barato? — esquema para Supabase
-- Pégalo completo en Supabase → SQL Editor → Run.

create table if not exists public.precios_tiendas (
  id text primary key,
  nombre text not null check (char_length(nombre) between 1 and 60),
  ciudad text not null check (char_length(ciudad) <= 40),
  sector text not null check (char_length(sector) <= 40),
  tipo text not null check (tipo in ('alimentos','tecnologia','ambos')),
  lat double precision not null,
  lng double precision not null,
  precios jsonb not null default '{}'::jsonb,
  creado timestamptz not null default now()
);

create table if not exists public.precios_productos (
  id text primary key check (id ~ '^[a-z0-9-]{1,45}$'),
  n text not null check (char_length(n) between 2 and 70),
  c text not null check (c in ('alimentos','tecnologia')),
  creado timestamptz not null default now()
);

alter table public.precios_tiendas enable row level security;
alter table public.precios_productos enable row level security;

-- Todos leen; cualquiera puede agregar tiendas y artículos. Nadie edita/borra directo.
drop policy if exists "leer tiendas" on public.precios_tiendas;
create policy "leer tiendas" on public.precios_tiendas for select to anon, authenticated using (true);
drop policy if exists "crear tiendas" on public.precios_tiendas;
create policy "crear tiendas" on public.precios_tiendas for insert to anon, authenticated with check (precios = '{}'::jsonb);
drop policy if exists "leer productos" on public.precios_productos;
create policy "leer productos" on public.precios_productos for select to anon, authenticated using (true);
drop policy if exists "crear productos" on public.precios_productos;
create policy "crear productos" on public.precios_productos for insert to anon, authenticated with check (true);

-- Guardar un precio (y si es promoción: precio de antes + fecha de vencimiento). Solo por esta función.
create or replace function public.precios_set_precio(
  p_tienda text, p_producto text, p_valor integer, p_fecha text default '',
  p_antes integer default null, p_hasta date default null)
returns void language plpgsql security definer set search_path = public as $$
declare
  hoy date := (now() at time zone 'America/Bogota')::date;
  obj jsonb;
begin
  if p_valor is null or p_valor < 100 or p_valor > 100000000 then raise exception 'Precio fuera de rango'; end if;
  if p_producto !~ '^[a-z0-9-]{1,45}$' then raise exception 'Producto inválido'; end if;
  obj := jsonb_build_object('p', p_valor, 'f', left(coalesce(p_fecha,''), 20), 'ej', false);
  if p_antes is not null then
    if p_antes <= p_valor or p_antes > p_valor * 10 then raise exception 'El precio de antes debe ser mayor que el de promoción'; end if;
    if p_hasta is null or p_hasta < hoy or p_hasta > hoy + 60 then raise exception 'La promoción debe vencer entre hoy y 60 días'; end if;
    obj := obj || jsonb_build_object('a', p_antes, 'h', to_char(p_hasta, 'YYYY-MM-DD'));
  end if;
  update public.precios_tiendas set precios = jsonb_set(precios, array[p_producto], obj, true) where id = p_tienda;
  if not found then raise exception 'Tienda no existe'; end if;
end; $$;
revoke all on function public.precios_set_precio(text,text,integer,text,integer,date) from public;
grant execute on function public.precios_set_precio(text,text,integer,text,integer,date) to anon, authenticated;

-- Tiempo real (para ver precios nuevos sin recargar)
do $$ begin
  begin alter publication supabase_realtime add table public.precios_tiendas; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.precios_productos; exception when duplicate_object then null; end;
end $$;

-- Datos de ejemplo (27 tiendas en Cali, Bogotá y Medellín, sin precios: solo se guardan precios reales reportados)
insert into public.precios_tiendas (id,nombre,ciudad,sector,tipo,lat,lng,precios) values
  ('cal-d1','D1 Sur','Cali','Sur','alimentos',3.37168,-76.53147,'{}'::jsonb),
  ('cal-ara','Ara Norte','Cali','Norte','alimentos',3.47657,-76.53225,'{}'::jsonb),
  ('cal-exito','Éxito Oriente','Cali','Oriente','alimentos',3.42746,-76.48424,'{}'::jsonb),
  ('cal-olimpica','Olímpica Oeste','Cali','Oeste','alimentos',3.45734,-76.54531,'{}'::jsonb),
  ('cal-carulla','Carulla Sur','Cali','Sur','alimentos',3.37197,-76.53431,'{}'::jsonb),
  ('cal-jumbo','Jumbo Norte','Cali','Norte','alimentos',3.47582,-76.52593,'{}'::jsonb),
  ('cal-alkosto','Alkosto Sur','Cali','Sur','ambos',3.37949,-76.52943,'{}'::jsonb),
  ('cal-ktronix','Ktronix Norte','Cali','Norte','tecnologia',3.47081,-76.53049,'{}'::jsonb),
  ('cal-falabella','Falabella Sur','Cali','Sur','tecnologia',3.37022,-76.53464,'{}'::jsonb),
  ('bog-d1','D1 Kennedy','Bogotá','Kennedy','alimentos',4.62418,-74.14805,'{}'::jsonb),
  ('bog-ara','Ara Suba','Bogotá','Suba','alimentos',4.74139,-74.08065,'{}'::jsonb),
  ('bog-exito','Éxito Centro','Bogotá','Centro','alimentos',4.60031,-74.07052,'{}'::jsonb),
  ('bog-olimpica','Olímpica Chapinero','Bogotá','Chapinero','alimentos',4.64993,-74.05708,'{}'::jsonb),
  ('bog-carulla','Carulla Usaquén','Bogotá','Usaquén','alimentos',4.70868,-74.03525,'{}'::jsonb),
  ('bog-jumbo','Jumbo Suba','Bogotá','Suba','alimentos',4.73802,-74.08648,'{}'::jsonb),
  ('bog-alkosto','Alkosto Kennedy','Bogotá','Kennedy','ambos',4.62738,-74.15172,'{}'::jsonb),
  ('bog-ktronix','Ktronix Usaquén','Bogotá','Usaquén','tecnologia',4.70107,-74.03132,'{}'::jsonb),
  ('bog-falabella','Falabella Suba','Bogotá','Suba','tecnologia',4.74441,-74.08873,'{}'::jsonb),
  ('med-d1','D1 Belén','Medellín','Belén','alimentos',6.2363,-75.60161,'{}'::jsonb),
  ('med-ara','Ara Robledo','Medellín','Robledo','alimentos',6.27859,-75.59008,'{}'::jsonb),
  ('med-exito','Éxito Centro','Medellín','Centro','alimentos',6.24323,-75.56735,'{}'::jsonb),
  ('med-olimpica','Olímpica Laureles','Medellín','Laureles','alimentos',6.24994,-75.59317,'{}'::jsonb),
  ('med-carulla','Carulla El Poblado','Medellín','El Poblado','alimentos',6.21327,-75.5722,'{}'::jsonb),
  ('med-jumbo','Jumbo Laureles','Medellín','Laureles','alimentos',6.24248,-75.597,'{}'::jsonb),
  ('med-alkosto','Alkosto El Poblado','Medellín','El Poblado','ambos',6.20894,-75.56298,'{}'::jsonb),
  ('med-ktronix','Ktronix Centro','Medellín','Centro','tecnologia',6.25299,-75.56552,'{}'::jsonb),
  ('med-falabella','Falabella Laureles','Medellín','Laureles','tecnologia',6.23985,-75.59411,'{}'::jsonb)
on conflict (id) do nothing;
