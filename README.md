# ¿Dónde está más barato?

App web para comparar precios de alimentos y tecnología por ciudad y sector, y saber dónde está más barato según tu ubicación. HTML + JavaScript puro, sin compilación.

## Archivos

| Archivo | Qué es |
|---|---|
| `index.html` | La app completa (interfaz y lógica) |
| `datos.js` | Capa de datos: Supabase si está configurado; si no, modo local con datos de ejemplo |
| `config.js` | Aquí van la URL y la clave anon de Supabase |
| `supabase.sql` | Tablas, permisos, función `set_precio`, tiempo real y 27 tiendas de ejemplo |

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

La clave anon es pública por diseño. Las políticas en `supabase.sql` permiten leer, agregar tiendas y artículos, y guardar precios solo mediante `set_precio` (que valida el rango). Nadie puede borrar ni editar directamente. Si la app se vuelve pública y masiva, conviene agregar login o un límite de peticiones.
