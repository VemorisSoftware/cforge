// ejemplos/typescript/navegador/main.ts — la biblioteca de C-Forge en el
// navegador. tsc deja main.js junto a index.html; el paquete texto-cfv/ va
// en la misma carpeta (cualquier servidor estático sirve: el .wasm se pide
// con fetch, así que file:// no funciona).
import { iniciar, ErrorCForge } from "./texto-cfv/index.mjs";

const cf = await iniciar();
const entrada = document.querySelector<HTMLTextAreaElement>("#entrada")!;
const salida = document.querySelector<HTMLPreElement>("#salida")!;

function actualizar(): void {
  const t = entrada.value;
  const lineas = [
    `palabras: ${cf.contar_palabras(t)}`,
    `título: ${cf.titulo(t)}`,
    `sha-256: ${cf.huella(new TextEncoder().encode(t))}`,
  ];
  try {
    lineas.push(`vocales: ${cf.porcentaje((t.match(/[aeiou]/gi) ?? []).length, t.length).toFixed(1)} %`);
  } catch (e) {
    lineas.push(e instanceof ErrorCForge ? `error: ${e.message}` : String(e));
  }
  salida.textContent = lineas.join("\n");
}
entrada.addEventListener("input", actualizar);
actualizar();
document.body.dataset.listo = "1";
