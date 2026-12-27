# Cierre de sesión — 27 de diciembre de 2026

**Asunto:** rediseño de tablas, menús y formularios a partir de cinco videos de ReUI, y corrección de dos fallas graves de datos.
**Punto de partida:** `main` en `52076c7` (316,178 bytes).
**Resultado:** `index.html` de **371,063 bytes** + `inter.woff2` (49,084). Probado en local; **no publicado**.

---

## Qué se tomó de cada video

| Video | Idea | Dónde quedó |
|---|---|---|
| Acciones de fila | Tres iconos con etiqueta y un menú "…" | Movimientos, Bolsas, Metas, Deudas, Me deben |
| 24 componentes | Tabla, filtros, campo numérico, tipo de archivo, índice que sigue la lectura, pasos, alerta | Ver "Componentes" |
| Texto a la izquierda | Alinear, agrupar por cercanía, opción elegida con palomita | Cifras, fichas de categoría, paneles |
| Menú 2026 | Encabezado con inicial, grupos, atajos, salida en rojo | Cuenta, periodo, filtros, vista, filas, selectores |
| Formulario de 78 campos | Pasos con palomita, etiqueta a la izquierda, resumen final, botón arriba | Alta, cuenta por cobrar, importar |

No se instaló React ni se copió código de ReUI: los componentes están escritos en el JavaScript de la app, para conservar un solo archivo, sin compilación y sin conexión.

## Fallas graves corregidas

1. **Un respaldo manipulado podía ejecutar código.** Identificadores, fechas y categorías de un `.json` se escribían en la página sin filtrar. Reproducido en la versión anterior (el código corrió 8 veces) y bloqueado en esta (0). Todo dato externo pasa ahora por `sanearEstado()`.
2. **Traer una nube vacía borraba el dispositivo.** Una cuenta recién creada devuelve listas vacías y la app las aceptaba. Ahora avisa y no cambia nada.

## Otras correcciones

- Gastar más que el periodo anterior salía en verde; ahora en rojo.
- El neto de cada día se calculaba solo con los movimientos de la página visible.
- "Te deben" del Resumen ignoraba el filtro Personal / Negocio.
- Si lo guardado se dañaba, la siguiente captura lo sobrescribía; ahora se aparta una copia en `rte_finanzas_v1_danado`.
- CSV: una nota que empieza con `=` ya no se vuelve fórmula en Excel.
- Un doble toque en "Importar" podía duplicar todo.
- Al cambiar un movimiento de ámbito desde Editar, la categoría se ajusta al catálogo nuevo.

## Funciones nuevas

Editar deudas, metas y topes; repetir un movimiento con fecha de hoy; cambiar categoría desde la fila; ordenar por columna; atajos Alt+N, Alt+B y Alt+1 a 6.

## Pruebas

- 110 comprobaciones de flujo completo, en escritorio y teléfono, sin errores de consola.
- Tres juegos de datos (normal, extremo, vacío) en 6 anchos, de 320 a 1920 px, sin desbordes.
- Revisión automática de accesibilidad (axe) sin hallazgos en 7 pantallas, en 390 y 1440 px. No sustituye una prueba con lector de pantalla.
- Con las cabeceras de `vercel.json`: fuente cargada, cero bloqueos.
- **No probado:** un teléfono real, Safari, ni la nube contra Supabase real.

## Cómo publicar

`inter.woff2` y `vercel.json` van en el mismo commit que `index.html`. Después, Ctrl + F5.
