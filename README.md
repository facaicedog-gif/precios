# ¿Dónde está más barato?

App web para comparar precios de alimentos y tecnología por ciudad y sector, y saber dónde está más barato según tu ubicación. HTML + JavaScript puro, sin compilación.

## Archivos

| Archivo | Qué es |
|---|---|
| `index.html` | La app completa (interfaz y lógica) |
| `datos.js` | Capa de datos: Supabase si está configurado; si no, modo local con datos de ejemplo |
| `config.js` | Aquí van la URL y la clave anon de Supabase |
| `supabase.sql` | Tablas `precios_tiendas` y `precios_productos`, permisos, función `precios_set_precio`, tiempo real y 27 tiendas sin precios |

## Base compartida (28-nov-2026)

- EN VIVO: los precios se comparten entre todos. Tablas `precios_*` en el proyecto de Supabase **mi-dia** (`hlnxrveoytobqrwrbdvi`), DEFINITIVO (decisión de Fabián, 28-nov: «Dejarla en mi-dia»). El plan gratuito permite 2 proyectos activos (veltrion-pruebas y mi-dia).
- Si algún día se muda a otro proyecto: correr `supabase.sql` allá, pasar los precios (`insert … select` desde mi-dia), cambiar URL y clave en `config.js`, subir `?v=` en index.html y `git push`. Luego borrar las tablas `precios_*` de mi-dia.
- Arrancó SIN precios de ejemplo: solo cuenta lo que la gente reporta.

## Lo que hace

- Buscador que entiende nombres mal escritos («arros», «aseite», «sebolla», «papel igienico») y sugiere el nombre correcto mientras escribes; catálogo `CATALOGO` en index.html (~120 productos comunes) además de los que ya tienen precio.
- Promociones (28-nov): al reportar un precio, casilla «🏷️ Es promoción» con «antes costaba» y «válida hasta» (máx. 60 días). Se guardan como `a` y `h` dentro del precio; `pv()` en index.html da el precio vigente (si la promo venció, vuelve al de antes). Sección «Promociones cerca de ti» ordenada por % de descuento.
- Mi lista de mercado: se guarda en el navegador (`prec_lista`), cantidades, tachar lo que ya está en el carrito, total «todo en una tienda» frente a «cada cosa donde está más barata», enviar por WhatsApp y copiar.

## Probar en local (sin Supabase)

```bash
cd C:/Users/USUARIO/Apps/precios-app
npx serve .        # o: python3 -m http.server 8080
```

Abre la dirección que te muestre. Sin `config.js` configurado, los datos quedan solo en tu navegador.

## Conectar Supabase (datos compartidos)

1. Crea un proyecto en Supabase (o usa uno existente).
2. SQL Editor → pega todo `supabase.sql` → Run.
3. Project Settings → API → copia la **Project URL** y la clave **anon/publishable** en `config.js`.
4. Recarga la app: los precios que guardes los verán todos.

## Dónde vive

- Carpeta: `C:\Users\USUARIO\Apps\precios-app` (repo git propio).
- Publicada en GitHub Pages: https://facaicedog-gif.github.io/precios/ (repo `facaicedog-gif/precios`, rama `main`, raíz). Publicar = `git push`.
- Vista previa local: configuración `precios-app` en `.claude/launch.json`, puerto 8794.
- Con HTTPS el botón "Usar mi GPS" funciona.
- Estilo: «Atlas de noche», el mismo de Mi día (encabezado azul #0b1f5c → #1D4ED8 con destello dorado, tarjetas blancas, Plus Jakarta Sans). El dorado marca solo al ganador.

## Cómo funciona "Buscar precio"

No usa APIs de pago. El botón abre la búsqueda del artículo en la web de la tienda (o Google Shopping); el usuario ve el precio y lo guarda. Las direcciones de búsqueda están en el objeto `BUSCA` de `index.html`.

## Para seguir trabajando con Claude Code

Abre la carpeta y pídele cambios, por ejemplo:

- "Agrega Barranquilla con sus sectores" → objeto `CIUDADES` en `index.html`.
- "Agrega Makro a las búsquedas" → objeto `BUSCA`.
- "Muestra un mapa con las tiendas" → por ejemplo con Leaflet.

## Seguridad

La clave anon es pública por diseño. Las políticas en `supabase.sql` permiten leer, agregar tiendas y artículos, y guardar precios solo mediante `precios_set_precio` (que valida el rango). Medido el 28-nov con la clave publicable: editar y borrar directo no tocan ninguna fila, una tienda nueva con precios se rechaza, y las tablas de Mi día no son accesibles. Nadie puede borrar ni editar directamente. Si la app se vuelve pública y masiva, conviene agregar login o un límite de peticiones.
