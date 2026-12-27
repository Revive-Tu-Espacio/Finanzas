-- ============================================================
-- 09-borrados.sql
-- Fecha: 27 de diciembre de 2026
--
-- Por qué existe: la nube solo sabía agregar y actualizar. Lo que
-- se borraba en la app seguía vivo aquí y regresaba al usar "Traer
-- lo que hay en la nube". Desde hoy la app manda la lista de lo
-- borrado y la nube la recuerda, para que tampoco lo reviva un
-- segundo dispositivo que todavía tenga la copia vieja.
--
-- Qué borra: ÚNICAMENTE registros que la persona borró en su app,
-- por identificador, y solo los suyos. Que algo falte en un
-- respaldo NO lo borra: un respaldo incompleto no destruye nada.
--
-- Seguro de correr más de una vez. Compatible con la versión
-- anterior de la app. No toca importar_respaldo ni
-- exportar_respaldo: solo las envolturas que llama la app.
--
-- Se corre UNA vez en el SQL Editor de Supabase, completo.
-- ============================================================

begin;

-- ---------- 1. Memoria de lo borrado ----------

create table if not exists public.borrados (
  usuario_id uuid not null references auth.users(id) on delete cascade,
  id_local   text not null check (char_length(id_local) between 1 and 80),
  borrado_en timestamptz not null default now(),
  primary key (usuario_id, id_local)
);

alter table public.borrados enable row level security;

drop policy if exists borrados_propios on public.borrados;
create policy borrados_propios on public.borrados
  for all using (auth.uid() = usuario_id) with check (auth.uid() = usuario_id);

revoke all on public.borrados from anon, authenticated;
grant select, insert on public.borrados to authenticated;

-- ---------- 2. Subir: guarda, y luego quita lo borrado ----------

create or replace function public.importar_respaldo_json(p_datos jsonb)
returns jsonb
language plpgsql
security invoker
set search_path to 'public'
as $function$
declare
  u uuid := auth.uid();
  r jsonb;
  rechazados jsonb;
begin
  if u is null then
    raise exception 'No hay sesión iniciada';
  end if;

  if jsonb_typeof(p_datos->'borrados') = 'array' then
    insert into borrados (usuario_id, id_local)
    select distinct u, x
    from jsonb_array_elements_text(p_datos->'borrados') as x
    where char_length(x) between 1 and 80
    limit 5000
    on conflict do nothing;
  end if;

  r := importar_respaldo(p_datos);

  delete from movimientos t        using borrados b where t.usuario_id = u and b.usuario_id = u and b.id_local = t.id_local;
  delete from metas t              using borrados b where t.usuario_id = u and b.usuario_id = u and b.id_local = t.id_local;
  delete from deudas t             using borrados b where t.usuario_id = u and b.usuario_id = u and b.id_local = t.id_local;
  delete from cuentas_por_cobrar t using borrados b where t.usuario_id = u and b.usuario_id = u and b.id_local = t.id_local;

  -- Los topes no tienen identificador: se quitan por categoría, y solo
  -- si el mismo respaldo no trae uno nuevo para ella.
  if jsonb_typeof(p_datos->'topesBorrados') = 'array' then
    delete from bolsas t
    where t.usuario_id = u
      and t.categoria in (select jsonb_array_elements_text(p_datos->'topesBorrados'))
      and not (coalesce(p_datos->'presupuesto', '{}'::jsonb) ? t.categoria);
  end if;

  -- Lo que este dispositivo mandó pero ya se había borrado en otro:
  -- se le avisa para que también lo quite de su lado.
  select coalesce(jsonb_agg(b.id_local), '[]'::jsonb) into rechazados
  from borrados b
  where b.usuario_id = u
    and b.id_local in (
      select e->>'id'
      from unnest(array['movimientos', 'metas', 'deudas', 'porCobrar']) as k,
           jsonb_array_elements(case when jsonb_typeof(p_datos->k) = 'array' then p_datos->k else '[]'::jsonb end) as e);

  return r || jsonb_build_object(
    'movimientos', (select count(*) from movimientos where usuario_id = u),
    'metas',       (select count(*) from metas where usuario_id = u),
    'deudas',      (select count(*) from deudas where usuario_id = u),
    'por_cobrar',  (select count(*) from cuentas_por_cobrar where usuario_id = u),
    'borrados',    rechazados);
end $function$;

-- ---------- 3. Bajar: incluye la lista de lo borrado ----------

create or replace function public.exportar_respaldo_json()
returns jsonb
language sql
security invoker
set search_path to 'public'
as $function$
  select exportar_respaldo() || jsonb_build_object('borrados', coalesce(
    (select jsonb_agg(id_local) from borrados where usuario_id = auth.uid()), '[]'::jsonb));
$function$;

-- ---------- 4. Permisos ----------
-- Postgres permite ejecutar toda función nueva a cualquiera (public).
-- Quitárselo solo a anon, como hacía el 04, no surtía efecto.

revoke execute on function public.importar_respaldo_json(jsonb) from public, anon;
revoke execute on function public.exportar_respaldo_json()      from public, anon;
revoke execute on function public.importar_respaldo(jsonb)      from public, anon;
revoke execute on function public.exportar_respaldo()           from public, anon;
grant execute on function public.importar_respaldo_json(jsonb) to authenticated;
grant execute on function public.exportar_respaldo_json()      to authenticated;
grant execute on function public.importar_respaldo(jsonb)      to authenticated;
grant execute on function public.exportar_respaldo()           to authenticated;

commit;

-- Que la API vea los cambios de inmediato.
notify pgrst, 'reload schema';

-- ---------- 5. Verificación (solo lectura) ----------
-- Debe decir: true | 1 | false | true

select
  (select relrowsecurity from pg_class where oid = 'public.borrados'::regclass)          as rls_activa,
  (select count(*) from pg_policies where schemaname = 'public' and tablename = 'borrados') as politicas,
  has_function_privilege('anon', 'public.importar_respaldo_json(jsonb)', 'execute')      as anonimo_puede,
  has_function_privilege('authenticated', 'public.importar_respaldo_json(jsonb)', 'execute') as con_sesion_puede;
