// tests/js/frontera.mjs RUTA_DEL_MODULO — corre casos.mjs en Node.js con el
// módulo de frontera.cfv. Sale con 1 si algo no coincide.
import { pathToFileURL } from "node:url";
import { probar } from "./casos.mjs";
const r = await probar(await import(pathToFileURL(process.argv[2]).href), console.log);
if (r.fallas) { console.log(`  ✗ js: ${r.fallas} de ${r.casos} casos fallaron`); process.exit(1); }
console.log(`  ✓ js: ${r.casos} casos (textos, bytes, números, booleanos, nulo, errores, tipos y recolector; memoria ${r.antes} → ${r.despues} MiB)`);
