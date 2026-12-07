// ejemplos/typescript/node/main.ts — la biblioteca de C-Forge desde Node.js.
//   cforge build ../texto.cfv --npm --release -o texto-cfv
//   npm install ./texto-cfv && npx tsc && node main.js
import { iniciar, ErrorCForge } from "texto-cfv";

const cf = await iniciar();
console.log(cf.contar_palabras("  C-Forge  en   Node.js "));   // 3
console.log(cf.titulo("hola desde c-forge"));                  // Hola Desde C-forge
console.log(cf.huella(new TextEncoder().encode("abc")));       // ba7816bf…
console.log(cf.negativo(new Uint8Array([0, 128, 255])));       // Uint8Array [255, 127, 0]
console.log(cf.porcentaje(1, 8));                              // 12.5
try {
  cf.porcentaje(1, 0);
} catch (e) {
  if (e instanceof ErrorCForge) console.log("error de C-Forge:", e.message);
}
