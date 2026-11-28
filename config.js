// Configuración de la app "¿Dónde está más barato?"
// Base compartida: tablas precios_* en el proyecto de Supabase "mi-dia" (hlnxrveoytobqrwrbdvi), de forma TEMPORAL
// hasta que exista el proyecto "apps"; para mudarla basta con cambiar estos dos valores y correr supabase.sql allá.
// Si los dejas vacíos, la app funciona en MODO LOCAL: los datos quedan solo en este navegador.
window.APP_CONFIG = {
  SUPABASE_URL: "https://hlnxrveoytobqrwrbdvi.supabase.co",
  SUPABASE_ANON_KEY: "sb_publishable_7lUwaSXNtHss01LRoIfM3A_0N3RwWNK"   // clave publicable (nunca la service_role)
};
