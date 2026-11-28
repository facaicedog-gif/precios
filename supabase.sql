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

-- Guardar un precio: solo por esta función (valida y escribe solo ese producto).
create or replace function public.precios_set_precio(p_tienda text, p_producto text, p_valor integer, p_fecha text default '')
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_valor is null or p_valor < 100 or p_valor > 100000000 then
    raise exception 'Precio fuera de rango';
  end if;
  if p_producto !~ '^[a-z0-9-]{1,45}$' then
    raise exception 'Producto inválido';
  end if;
  update public.precios_tiendas
     set precios = jsonb_set(precios, array[p_producto],
                   jsonb_build_object('p', p_valor, 'f', left(coalesce(p_fecha,''), 20), 'ej', false), true)
   where id = p_tienda;
  if not found then raise exception 'Tienda no existe'; end if;
end;
$$;
revoke all on function public.precios_set_precio(text,text,integer,text) from public;
grant execute on function public.precios_set_precio(text,text,integer,text) to anon, authenticated;

-- Tiempo real (para ver precios nuevos sin recargar)
do $$ begin
  begin alter publication supabase_realtime add table public.precios_tiendas; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.precios_productos; exception when duplicate_object then null; end;
end $$;

-- Datos de ejemplo (27 tiendas en Cali, Bogotá y Medellín, precios marcados "ej": true)
insert into public.precios_tiendas (id,nombre,ciudad,sector,tipo,lat,lng,precios) values
  ('cal-d1','D1 Sur','Cali','Sur','alimentos',3.37168,-76.53147,'{"arroz": {"p": 4090, "f": "", "ej": true}, "huevos": {"p": 14740, "f": "", "ej": true}, "leche": {"p": 3740, "f": "", "ej": true}, "cafe": {"p": 15940, "f": "", "ej": true}, "pollo": {"p": 11390, "f": "", "ej": true}, "papa": {"p": 2440, "f": "", "ej": true}, "azucar": {"p": 3790, "f": "", "ej": true}}'::jsonb),
  ('cal-ara','Ara Norte','Cali','Norte','alimentos',3.47657,-76.53225,'{"arroz": {"p": 4390, "f": "", "ej": true}, "huevos": {"p": 16640, "f": "", "ej": true}, "aceite": {"p": 9690, "f": "", "ej": true}, "cafe": {"p": 16440, "f": "", "ej": true}, "pollo": {"p": 12640, "f": "", "ej": true}, "papa": {"p": 2540, "f": "", "ej": true}, "azucar": {"p": 3990, "f": "", "ej": true}}'::jsonb),
  ('cal-exito','Éxito Oriente','Cali','Oriente','alimentos',3.42746,-76.48424,'{"huevos": {"p": 18440, "f": "", "ej": true}, "leche": {"p": 4340, "f": "", "ej": true}, "aceite": {"p": 11340, "f": "", "ej": true}, "cafe": {"p": 20290, "f": "", "ej": true}, "pollo": {"p": 13590, "f": "", "ej": true}, "papa": {"p": 2890, "f": "", "ej": true}, "azucar": {"p": 4790, "f": "", "ej": true}}'::jsonb),
  ('cal-olimpica','Olímpica Oeste','Cali','Oeste','alimentos',3.45734,-76.54531,'{"arroz": {"p": 4690, "f": "", "ej": true}, "huevos": {"p": 16590, "f": "", "ej": true}, "leche": {"p": 3990, "f": "", "ej": true}, "aceite": {"p": 11140, "f": "", "ej": true}, "cafe": {"p": 19490, "f": "", "ej": true}, "pollo": {"p": 13590, "f": "", "ej": true}, "papa": {"p": 2790, "f": "", "ej": true}, "azucar": {"p": 4590, "f": "", "ej": true}}'::jsonb),
  ('cal-carulla','Carulla Sur','Cali','Sur','alimentos',3.37197,-76.53431,'{"arroz": {"p": 5290, "f": "", "ej": true}, "huevos": {"p": 20540, "f": "", "ej": true}, "leche": {"p": 5140, "f": "", "ej": true}, "aceite": {"p": 12540, "f": "", "ej": true}, "cafe": {"p": 20790, "f": "", "ej": true}, "pollo": {"p": 15040, "f": "", "ej": true}, "papa": {"p": 3090, "f": "", "ej": true}, "azucar": {"p": 4990, "f": "", "ej": true}}'::jsonb),
  ('cal-jumbo','Jumbo Norte','Cali','Norte','alimentos',3.47582,-76.52593,'{"arroz": {"p": 4590, "f": "", "ej": true}, "huevos": {"p": 17690, "f": "", "ej": true}, "leche": {"p": 4440, "f": "", "ej": true}, "aceite": {"p": 10790, "f": "", "ej": true}, "cafe": {"p": 18790, "f": "", "ej": true}, "pollo": {"p": 14240, "f": "", "ej": true}, "papa": {"p": 2690, "f": "", "ej": true}, "azucar": {"p": 4390, "f": "", "ej": true}}'::jsonb),
  ('cal-alkosto','Alkosto Sur','Cali','Sur','ambos',3.37949,-76.52943,'{"celular": {"p": 873900, "f": "", "ej": true}, "portatil": {"p": 2322900, "f": "", "ej": true}, "tv": {"p": 1544900, "f": "", "ej": true}, "audifonos": {"p": 167900, "f": "", "ej": true}, "tablet": {"p": 760900, "f": "", "ej": true}, "arroz": {"p": 4790, "f": "", "ej": true}, "huevos": {"p": 17240, "f": "", "ej": true}, "leche": {"p": 4190, "f": "", "ej": true}, "aceite": {"p": 10740, "f": "", "ej": true}, "cafe": {"p": 18690, "f": "", "ej": true}, "pollo": {"p": 12640, "f": "", "ej": true}, "papa": {"p": 2790, "f": "", "ej": true}, "azucar": {"p": 4440, "f": "", "ej": true}}'::jsonb),
  ('cal-ktronix','Ktronix Norte','Cali','Norte','tecnologia',3.47081,-76.53049,'{"celular": {"p": 924900, "f": "", "ej": true}, "portatil": {"p": 2531900, "f": "", "ej": true}, "tv": {"p": 1554900, "f": "", "ej": true}, "audifonos": {"p": 179900, "f": "", "ej": true}, "tablet": {"p": 749900, "f": "", "ej": true}}'::jsonb),
  ('cal-falabella','Falabella Sur','Cali','Sur','tecnologia',3.37022,-76.53464,'{"celular": {"p": 955900, "f": "", "ej": true}, "portatil": {"p": 2669900, "f": "", "ej": true}, "tv": {"p": 1639900, "f": "", "ej": true}, "audifonos": {"p": 177900, "f": "", "ej": true}, "tablet": {"p": 803900, "f": "", "ej": true}}'::jsonb),
  ('bog-d1','D1 Kennedy','Bogotá','Kennedy','alimentos',4.62418,-74.14805,'{"huevos": {"p": 16290, "f": "", "ej": true}, "leche": {"p": 3840, "f": "", "ej": true}, "aceite": {"p": 9940, "f": "", "ej": true}, "cafe": {"p": 18140, "f": "", "ej": true}, "pollo": {"p": 12340, "f": "", "ej": true}, "papa": {"p": 2440, "f": "", "ej": true}, "azucar": {"p": 4040, "f": "", "ej": true}}'::jsonb),
  ('bog-ara','Ara Suba','Bogotá','Suba','alimentos',4.74139,-74.08065,'{"arroz": {"p": 4290, "f": "", "ej": true}, "huevos": {"p": 16490, "f": "", "ej": true}, "leche": {"p": 4040, "f": "", "ej": true}, "cafe": {"p": 18790, "f": "", "ej": true}, "pollo": {"p": 12940, "f": "", "ej": true}, "papa": {"p": 2590, "f": "", "ej": true}, "azucar": {"p": 4340, "f": "", "ej": true}}'::jsonb),
  ('bog-exito','Éxito Centro','Bogotá','Centro','alimentos',4.60031,-74.07052,'{"arroz": {"p": 4990, "f": "", "ej": true}, "huevos": {"p": 19840, "f": "", "ej": true}, "leche": {"p": 4790, "f": "", "ej": true}, "aceite": {"p": 12140, "f": "", "ej": true}, "cafe": {"p": 20490, "f": "", "ej": true}, "pollo": {"p": 13790, "f": "", "ej": true}, "azucar": {"p": 4690, "f": "", "ej": true}}'::jsonb),
  ('bog-olimpica','Olímpica Chapinero','Bogotá','Chapinero','alimentos',4.64993,-74.05708,'{"arroz": {"p": 5140, "f": "", "ej": true}, "huevos": {"p": 18790, "f": "", "ej": true}, "leche": {"p": 4240, "f": "", "ej": true}, "aceite": {"p": 10890, "f": "", "ej": true}, "cafe": {"p": 19740, "f": "", "ej": true}, "pollo": {"p": 14340, "f": "", "ej": true}, "papa": {"p": 2890, "f": "", "ej": true}, "azucar": {"p": 4390, "f": "", "ej": true}}'::jsonb),
  ('bog-carulla','Carulla Usaquén','Bogotá','Usaquén','alimentos',4.70868,-74.03525,'{"arroz": {"p": 5940, "f": "", "ej": true}, "huevos": {"p": 20290, "f": "", "ej": true}, "leche": {"p": 5040, "f": "", "ej": true}, "aceite": {"p": 13890, "f": "", "ej": true}, "cafe": {"p": 22590, "f": "", "ej": true}, "pollo": {"p": 16640, "f": "", "ej": true}, "papa": {"p": 3240, "f": "", "ej": true}, "azucar": {"p": 5640, "f": "", "ej": true}}'::jsonb),
  ('bog-jumbo','Jumbo Suba','Bogotá','Suba','alimentos',4.73802,-74.08648,'{"arroz": {"p": 5290, "f": "", "ej": true}, "huevos": {"p": 17990, "f": "", "ej": true}, "leche": {"p": 4290, "f": "", "ej": true}, "cafe": {"p": 20190, "f": "", "ej": true}, "pollo": {"p": 14790, "f": "", "ej": true}, "papa": {"p": 3040, "f": "", "ej": true}, "azucar": {"p": 4540, "f": "", "ej": true}}'::jsonb),
  ('bog-alkosto','Alkosto Kennedy','Bogotá','Kennedy','ambos',4.62738,-74.15172,'{"celular": {"p": 871900, "f": "", "ej": true}, "portatil": {"p": 2478900, "f": "", "ej": true}, "tv": {"p": 1517900, "f": "", "ej": true}, "audifonos": {"p": 168900, "f": "", "ej": true}, "tablet": {"p": 724900, "f": "", "ej": true}, "arroz": {"p": 4990, "f": "", "ej": true}, "huevos": {"p": 17440, "f": "", "ej": true}, "leche": {"p": 4290, "f": "", "ej": true}, "aceite": {"p": 11140, "f": "", "ej": true}, "cafe": {"p": 19790, "f": "", "ej": true}, "pollo": {"p": 13540, "f": "", "ej": true}, "papa": {"p": 2890, "f": "", "ej": true}, "azucar": {"p": 4540, "f": "", "ej": true}}'::jsonb),
  ('bog-ktronix','Ktronix Usaquén','Bogotá','Usaquén','tecnologia',4.70107,-74.03132,'{"celular": {"p": 885900, "f": "", "ej": true}, "portatil": {"p": 2543900, "f": "", "ej": true}, "tv": {"p": 1568900, "f": "", "ej": true}, "audifonos": {"p": 167900, "f": "", "ej": true}, "tablet": {"p": 813900, "f": "", "ej": true}}'::jsonb),
  ('bog-falabella','Falabella Suba','Bogotá','Suba','tecnologia',4.74441,-74.08873,'{"celular": {"p": 1016900, "f": "", "ej": true}, "portatil": {"p": 2733900, "f": "", "ej": true}, "tv": {"p": 1691900, "f": "", "ej": true}, "audifonos": {"p": 188900, "f": "", "ej": true}, "tablet": {"p": 840900, "f": "", "ej": true}}'::jsonb),
  ('med-d1','D1 Belén','Medellín','Belén','alimentos',6.2363,-75.60161,'{"arroz": {"p": 4190, "f": "", "ej": true}, "huevos": {"p": 16240, "f": "", "ej": true}, "leche": {"p": 3890, "f": "", "ej": true}, "aceite": {"p": 10340, "f": "", "ej": true}, "cafe": {"p": 17340, "f": "", "ej": true}, "pollo": {"p": 12190, "f": "", "ej": true}, "papa": {"p": 2490, "f": "", "ej": true}, "azucar": {"p": 4040, "f": "", "ej": true}}'::jsonb),
  ('med-ara','Ara Robledo','Medellín','Robledo','alimentos',6.27859,-75.59008,'{"arroz": {"p": 4640, "f": "", "ej": true}, "huevos": {"p": 16240, "f": "", "ej": true}, "leche": {"p": 4090, "f": "", "ej": true}, "aceite": {"p": 9740, "f": "", "ej": true}, "cafe": {"p": 16690, "f": "", "ej": true}, "pollo": {"p": 11840, "f": "", "ej": true}, "papa": {"p": 2640, "f": "", "ej": true}, "azucar": {"p": 3990, "f": "", "ej": true}}'::jsonb),
  ('med-exito','Éxito Centro','Medellín','Centro','alimentos',6.24323,-75.56735,'{"arroz": {"p": 5290, "f": "", "ej": true}, "huevos": {"p": 17890, "f": "", "ej": true}, "leche": {"p": 4490, "f": "", "ej": true}, "aceite": {"p": 12240, "f": "", "ej": true}, "cafe": {"p": 19290, "f": "", "ej": true}, "pollo": {"p": 14290, "f": "", "ej": true}, "papa": {"p": 2840, "f": "", "ej": true}, "azucar": {"p": 4840, "f": "", "ej": true}}'::jsonb),
  ('med-olimpica','Olímpica Laureles','Medellín','Laureles','alimentos',6.24994,-75.59317,'{"arroz": {"p": 4540, "f": "", "ej": true}, "huevos": {"p": 17790, "f": "", "ej": true}, "leche": {"p": 4090, "f": "", "ej": true}, "aceite": {"p": 11390, "f": "", "ej": true}, "cafe": {"p": 18240, "f": "", "ej": true}, "pollo": {"p": 12890, "f": "", "ej": true}, "papa": {"p": 2740, "f": "", "ej": true}, "azucar": {"p": 4490, "f": "", "ej": true}}'::jsonb),
  ('med-carulla','Carulla El Poblado','Medellín','El Poblado','alimentos',6.21327,-75.5722,'{"arroz": {"p": 5440, "f": "", "ej": true}, "huevos": {"p": 20790, "f": "", "ej": true}, "leche": {"p": 4840, "f": "", "ej": true}, "cafe": {"p": 22190, "f": "", "ej": true}, "papa": {"p": 3340, "f": "", "ej": true}, "azucar": {"p": 5040, "f": "", "ej": true}}'::jsonb),
  ('med-jumbo','Jumbo Laureles','Medellín','Laureles','alimentos',6.24248,-75.597,'{"arroz": {"p": 4890, "f": "", "ej": true}, "huevos": {"p": 18040, "f": "", "ej": true}, "leche": {"p": 4290, "f": "", "ej": true}, "aceite": {"p": 11290, "f": "", "ej": true}, "cafe": {"p": 18640, "f": "", "ej": true}, "pollo": {"p": 13140, "f": "", "ej": true}, "papa": {"p": 2790, "f": "", "ej": true}, "azucar": {"p": 4740, "f": "", "ej": true}}'::jsonb),
  ('med-alkosto','Alkosto El Poblado','Medellín','El Poblado','ambos',6.20894,-75.56298,'{"celular": {"p": 865900, "f": "", "ej": true}, "portatil": {"p": 2414900, "f": "", "ej": true}, "tv": {"p": 1476900, "f": "", "ej": true}, "audifonos": {"p": 164900, "f": "", "ej": true}, "tablet": {"p": 715900, "f": "", "ej": true}, "arroz": {"p": 4840, "f": "", "ej": true}, "huevos": {"p": 17390, "f": "", "ej": true}, "leche": {"p": 4140, "f": "", "ej": true}, "aceite": {"p": 10840, "f": "", "ej": true}, "cafe": {"p": 19440, "f": "", "ej": true}, "pollo": {"p": 12940, "f": "", "ej": true}, "papa": {"p": 2840, "f": "", "ej": true}, "azucar": {"p": 4440, "f": "", "ej": true}}'::jsonb),
  ('med-ktronix','Ktronix Centro','Medellín','Centro','tecnologia',6.25299,-75.56552,'{"celular": {"p": 924900, "f": "", "ej": true}, "portatil": {"p": 2562900, "f": "", "ej": true}, "tv": {"p": 1657900, "f": "", "ej": true}, "audifonos": {"p": 186900, "f": "", "ej": true}, "tablet": {"p": 773900, "f": "", "ej": true}}'::jsonb),
  ('med-falabella','Falabella Laureles','Medellín','Laureles','tecnologia',6.23985,-75.59411,'{"celular": {"p": 1007900, "f": "", "ej": true}, "portatil": {"p": 2688900, "f": "", "ej": true}, "tv": {"p": 1695900, "f": "", "ej": true}, "audifonos": {"p": 178900, "f": "", "ej": true}, "tablet": {"p": 801900, "f": "", "ej": true}}'::jsonb)
on conflict (id) do nothing;
