# Cierre — 27 de diciembre de 2026 (segunda parte)

Repetidos, borrados que regresaban y comas en las cantidades.

**Estado: publicado.** Commit `f505108`, 27-dic 16:16 h. La página en línea se
comparó con el archivo entregado y es idéntica (399,453 bytes). El SQL se
corrió en Supabase y dio el resultado esperado.

## Qué pasaba

| Causa | Antes | Ahora |
|---|---|---|
| La nube nunca se enteraba de los borrados | Borrar, subir y traer: todo regresaba | No regresa |
| Dos ventanas abiertas: la vieja pisaba a la nueva | Lo borrado revivía | Se mezclan |
| Importar dos veces el mismo archivo de cobros | Se duplicaban | Entran una vez |
| Capturar dos veces lo mismo | Sin aviso | Avisa y deja decidir |

## Error de la entrega anterior

El arreglo de "traer de una nube vacía" estaba incompleto. La base crea un
perfil "Sin nombre" al registrarse, así que una cuenta nueva no contaba como
vacía y "Traer" borraba lo del dispositivo. Corregido: el perfil ya no cuenta.

## Base de datos

`supabase/09-borrados.sql`: tabla `borrados` con RLS (cada quien ve lo suyo) y
las dos funciones de respaldo actualizadas. También quita a visitantes sin
sesión el permiso de ejecutar esas funciones: el `revoke` del archivo 04 no
surtía efecto porque PUBLIC lo conservaba. Se puede correr más de una vez.
Resultado esperado al final: `true | 1 | false | true`.

## Cantidades

Comas mientras se escribe, en todos los campos de cantidad. El buscador encuentra
lo mismo con `30000`, `30,000` o `$30,000`. Máximo doce cifras y dos decimales.
Al teclear, la coma siempre es de miles; el decimal es el punto.

## Pruebas (Chrome y Postgres 16 locales)

45 de borrados y nube, 132 de cantidades, 110 de regresión: todas pasan. Sin
desbordes de 320 a 1920 px ni avisos de accesibilidad automáticos.

**No probado:** el ciclo completo de borrar y traer con una cuenta real, un
teléfono real ni Safari.

## Lo que queda por hacer

- [ ] Ctrl+F5 en todos los equipos
- [ ] Quitar los repetidos anteriores (Ajustes → Repetidos)
- [ ] Quitar de la nube lo ya borrado (Ajustes → Nube), desde el equipo con
      los datos correctos
- [ ] Prueba real: registrar, guardar en la nube, borrar, guardar, traer
- [ ] Correo propio (SMTP) antes de invitar a más personas
- [ ] Comparar los permisos reales de la base con el esquema del repo

## Archivos

| Archivo | Qué cambió |
|---|---|
| `index.html` | Secciones 4-bis (guardar sin revivir ni repetir) y 4-ter (dinero) |
| `supabase/09-borrados.sql` | Nuevo |
| `CONTINUIDAD.md` | Estado, pendientes y lecciones |
