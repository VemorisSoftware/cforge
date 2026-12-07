// benchmarks/wasm_js/funciones.mjs — las mismas funciones en JavaScript puro.
export function fib(n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }
export function primos(n) {
  let cantidad = 0;
  for (let c = 2; c <= n; c++) {
    let primo = true;
    for (let d = 2; d * d <= c && primo; d++) if (c % d === 0) primo = false;
    if (primo) cantidad++;
  }
  return cantidad;
}
export function adler(datos) {
  let a = 1, b = 0;
  for (let i = 0; i < datos.length; i++) { a = (a + datos[i]) % 65521; b = (b + a) % 65521; }
  return b * 65536 + a;
}
export function sumar(a, b) { return a + b; }
export function mayusculas(s) { return s.toUpperCase(); }
