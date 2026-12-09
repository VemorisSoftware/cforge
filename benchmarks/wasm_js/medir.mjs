// benchmarks/wasm_js/medir.mjs — la misma función en C-Forge (wasm), en
// JavaScript puro y en Rust (wasm32), llamadas desde Node.js.
//   node medir.mjs cf/funciones.mjs [rust.wasm]
// Cada caso: calentamiento (al menos 3 llamadas y 500 ms, igual para las
// tres versiones: V8 compila primero rápido y optimiza después en segundo
// plano) y la mediana de 7 corridas (ms).
import { readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";
import * as js from "./funciones.mjs";

const [rutaCf, rutaRust] = process.argv.slice(2);
const cf = await (await import(pathToFileURL(rutaCf).href)).iniciar();
let rs = null;
if (rutaRust) {
  const { instance } = await WebAssembly.instantiate(readFileSync(rutaRust), {});
  const e = instance.exports;
  let buf = 0, cap = 0;
  rs = {
    fib: (n) => Number(e.fib(BigInt(n))),
    primos: (n) => Number(e.primos(BigInt(n))),
    sumar: (a, b) => Number(e.sumar(BigInt(a), BigInt(b))),
    adler: (datos) => {
      if (datos.length > cap) { cap = datos.length; buf = e.reservar_bytes(cap); }
      new Uint8Array(e.memory.buffer, buf, datos.length).set(datos);
      return Number(e.adler(buf, datos.length));
    },
  };
}

function medir(f) {
  const inicio = performance.now();
  for (let i = 0; i < 200 && (i < 3 || performance.now() - inicio < 500); i++) f();
  const t = [];
  for (let i = 0; i < 7; i++) { const a = performance.now(); f(); t.push(performance.now() - a); }
  t.sort((x, y) => x - y);
  return t[3];
}

const datos = new Uint8Array(1 << 20).map((_, i) => (i * 7 + 3) & 255);
const texto = "hola mundo desde c-forge ".repeat(12000);
const casos = [
  ["fib(27)", (m) => m.fib(27)],
  ["primos(100000)", (m) => m.primos(100000)],
  ["adler (1 MiB de bytes)", (m) => m.adler(datos)],
  ["sumar × 100000 llamadas", (m) => { let s = 0; for (let i = 0; i < 100000; i++) s = m.sumar(s, 1); return s; }],
  ["mayusculas (300 KB de texto)", (m) => m.mayusculas(texto)],
];

const fmt = (x) => (x == null ? "—" : x.toFixed(1));
console.log(`Node ${process.version} · ${process.platform} ${process.arch}\n`);
console.log("| Caso | C-Forge wasm | JavaScript | Rust wasm | C-Forge / JS | C-Forge / Rust |");
console.log("|---|---:|---:|---:|---:|---:|");
for (const [nombre, f] of casos) {
  const rc = f(cf), rj = f(js);
  if (rc !== rj) throw new Error(`${nombre}: C-Forge y JavaScript no coinciden`);
  const tieneRust = rs && (nombre.startsWith("mayusculas") ? false : true);
  if (tieneRust && f(rs) !== rj) throw new Error(`${nombre}: Rust y JavaScript no coinciden`);
  const tc = medir(() => f(cf)), tj = medir(() => f(js));
  const tr = tieneRust ? medir(() => f(rs)) : null;
  console.log(`| ${nombre} | ${fmt(tc)} | ${fmt(tj)} | ${fmt(tr)} | ${(tc / tj).toFixed(1)}× | ${tr ? (tc / tr).toFixed(1) + "×" : "—"} |`);
}
