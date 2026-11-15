# Cierre de sesión — 15 de noviembre de 2026

**Asunto:** rediseño visual inspirado en ClickUp, conservando la imagen de Revive tu Espacio.
**Resultado:** implementado y probado en local. **No se ha publicado.**
**Commit sugerido:** `feat(ui): capa visual 2026-11 — barra lateral, iconos por categoría, dona de gasto y movimiento`

---

## Punto de partida

`index.html` de `main` en `2460e25` (288,276 bytes), clonado directo del repo.
Resultado: **316,178 bytes (+27,902)**. Casi todo el aumento es CSS nuevo y el
catálogo de iconos; la lógica de datos no se tocó.

## Qué cambió

**1. Capa visual al final del `<style>`** ("CAPA VISUAL 2026-11"). Gana la
cascada sin editar las reglas viejas. Para revertir el look basta con quitar
ese bloque y los cambios de marcado listados abajo.

**2. Barra lateral en escritorio (≥1024 px)**, al estilo de ClickUp: sello de
la marca, botón "Registrar movimiento", secciones con contador, Ajustes y la
persona usuaria al pie. En el teléfono no aparece: sigue mandando la barra
inferior. En escritorio se ocultan la barra inferior y el botón flotante.

**3. Encabezado translúcido y miga de pan** ("Revive tu Espacio / Resumen").

**4. Icono y color por categoría.** 31 categorías, 12 tonos de tierra que
conviven con el verde de la marca. Todas las parejas tinta/fondo pasan 4.5:1.
Una categoría desconocida (p. ej. traída de Excel) cae en "Otros".
Aparece en: filas de movimiento, barras del resumen, bolsas, fichas de captura
y chips de filtro.

**5. Movimientos como tabla en pantallas anchas** (Concepto · Categoría ·
Método · Monto) con encabezados de día en pastilla. En el teléfono la fila
sigue compacta. Se resuelve con *container queries*, sin JavaScript.

**6. Dona de gasto** en "En qué se fue": cinco categorías y "lo demás" en gris,
con total al centro, la categoría que más pesó y descripción para lector de
pantalla. Las barras debajo funcionan como leyenda.

**7. Movimiento.** Solo al cambiar de sección: entrada escalonada de tarjetas,
barras que crecen, dona que se traza. Hoja con subida, panel con curva de
salida, aviso flotante con entrada suave, botones que ceden al presionar.
Todo se apaga con `prefers-reduced-motion`.

**8. Cifras en sans tabular;** la serif queda solo en el saldo principal y en
el campo de monto.

## Errores corregidos de paso

- El `<main>` mostraba un **marco verde** alrededor del contenido al cambiar de
  sección (foco programático). `#vista:focus{outline:none}`.
- En la pantalla de alta se veían **la campana y el engrane** aunque tenían
  `hidden`: `display:grid` le ganaba al atributo. Mismo patrón que la línea
  537 ya resolvía para `.nav` y `.fab`.

## Pruebas

- Datos normales y caso extremo (montos de $98 millones, notas de 100+
  caracteres, categoría desconocida, ámbito negocio, nombre largo) a 320 px y
  1440 px. Cinco roturas encontradas y corregidas: la marca "Negocio" se
  encimaba en Método, montos grandes se salían de su columna, el neto del día
  partía el signo, el paginador desbordaba a 320 px y el nombre de la meta se
  cortaba sin puntos suspensivos.
- Flujos completos en teléfono y escritorio: registrar gasto (se guarda),
  abrir el panel de un movimiento, cerrar con Escape, abrir el abono a deuda.
  Cero errores en consola.

## Decisiones abiertas

- En deudas, a 320 px el nombre largo de la deuda se reduce a "Cré…" porque la
  fila carga dos botones. Opción: permitir dos renglones al nombre.
- No hay modo oscuro todavía; la paleta de categorías está pensada para que
  sea fácil agregarlo (cada tono es una pareja tinta/fondo).

## Cómo publicar

Seguir la rutina de siempre. Tamaño esperado: **316,178 bytes**.
Después de publicar: Ctrl + F5 en la app.
