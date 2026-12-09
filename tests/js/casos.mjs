// tests/js/casos.mjs — lo que cruza entre JavaScript y C-Forge (frontera.cfv):
// lo corren frontera.mjs (Node.js) y navegador.html (Chromium).
export async function probar(m, log) {
  const { iniciar, ErrorCForge } = m;
  const cf = await iniciar({ js: { desde_js: (t) => t.toUpperCase() + "✓" } });
  let fallas = 0, casos = 0;
  const igual = (a, b) => JSON.stringify(a, (k, v) => (v instanceof Uint8Array ? [...v] : v)) === JSON.stringify(b, (k, v) => (v instanceof Uint8Array ? [...v] : v));
  function ver(nombre, obtenido, esperado) {
    casos++;
    if (!igual(obtenido, esperado)) { fallas++; log(`  ✗ ${nombre}: ${String(obtenido).slice(0, 80)} ≠ ${String(esperado).slice(0, 80)}`); }
  }
  function error(nombre, f, clase, texto) {
    casos++;
    try { f(); fallas++; log(`  ✗ ${nombre}: no lanzó`); }
    catch (e) {
      if (!(e instanceof clase) || (texto && !e.message.includes(texto))) { fallas++; log(`  ✗ ${nombre}: ${e.name}: ${e.message}`); }
    }
  }
  const enc = new TextEncoder();
  // textos (UTF-8, emoji, NUL, vacío, > 1 MiB)
  for (const t of ["", "hola", "ñandú — acción", "🚀👩🏽‍💻", "a\u0000b", "x".repeat(70000), "é".repeat(600000)]) {
    ver(`eco_texto(${t.length})`, cf.eco_texto(t), t);
    ver(`largo_texto(${t.length})`, cf.largo_texto(t), enc.encode(t).length);
  }
  // bytes (0..255, vacío, ArrayBuffer, número[], subarray, 3 MiB)
  const todos = Uint8Array.from({ length: 256 }, (_, i) => i);
  ver("eco_bytes 0..255", cf.eco_bytes(todos), todos);
  ver("eco_bytes vacío", cf.eco_bytes(new Uint8Array(0)), new Uint8Array(0));
  ver("eco_bytes ArrayBuffer", cf.eco_bytes(todos.buffer), todos);
  ver("eco_bytes número[]", cf.eco_bytes([1, 2, 250]), new Uint8Array([1, 2, 250]));
  ver("eco_bytes subarray", cf.eco_bytes(todos.subarray(10, 13)), new Uint8Array([10, 11, 12]));
  const grande = Uint8Array.from({ length: 3 << 20 }, (_, i) => (i * 31) & 255);
  ver("suma_bytes 3 MiB", cf.suma_bytes(grande), grande.reduce((a, b) => a + b, 0));
  ver("bytes_de 1000", cf.bytes_de(1000), Uint8Array.from({ length: 1000 }, (_, i) => i % 256));
  ver("bytes_de es Uint8Array", cf.bytes_de(3) instanceof Uint8Array, true);
  // números y booleanos
  for (const n of [0, 1, -1, 2 ** 53 - 1, -(2 ** 53 - 1), 123456789]) ver(`eco_entero(${n})`, cf.eco_entero(n), n);
  ver("eco_entero(bigint)", cf.eco_entero(42n), 42);
  for (const x of [0, -0.5, 3.141592653589793, 1e300, -1e-300]) ver(`eco_numero(${x})`, cf.eco_numero(x), x);
  ver("eco_numero(Infinity)", cf.eco_numero(Infinity), Infinity);
  ver("eco_numero(NaN)", Number.isNaN(cf.eco_numero(NaN)), true);
  ver("negar(true)", cf.negar(true), false);
  ver("negar(false)", cf.negar(false), true);
  ver("nada()", cf.nada(), undefined);
  ver("unir", cf.unir("ñ", 7, 2.5, true, [1, 2, 3]), "ñ|7|2.5|verdadero|3");
  // desde la 6.24 el tipo anotado se exige: retornar un número donde dice texto es un error
  error("numero_como_texto", () => cf.numero_como_texto(), ErrorCForge, "el valor de retorno espera texto");
  ver("ida_y_vuelta", cf.ida_y_vuelta("ñu"), "[ÑU→JS✓]");
  // errores de C-Forge → ErrorCForge
  error("lanza", () => cf.lanza("falló ñandú 🚀"), ErrorCForge, "falló ñandú 🚀");
  error("fuera_de_rango", () => cf.fuera_de_rango(), ErrorCForge, "fuera de rango");
  error("division por cero", () => cf.division(1, 0), ErrorCForge, "");
  error("no_es_bytes", () => cf.no_es_bytes(), ErrorCForge, "se esperaba bytes");
  ver("sigue andando tras errores", cf.eco_texto("ok"), "ok");
  // tipos equivocados desde JavaScript → TypeError / RangeError (sin llamar)
  error("texto con número", () => cf.eco_texto(5), TypeError, "debe ser texto");
  error("entero con decimal", () => cf.eco_entero(1.5), TypeError, "entero");
  error("entero fuera de 62 bits", () => cf.eco_entero(2n ** 63n), RangeError, "62 bits");
  error("número con texto", () => cf.eco_numero("1"), TypeError, "número");
  error("booleano con número", () => cf.negar(1), TypeError, "booleano");
  error("bytes con texto", () => cf.eco_bytes("abc"), TypeError, "Uint8Array");
  error("argumentos de menos", () => cf.eco_texto(), TypeError, "se esperaban 1");
  // recolector: 300 000 llamadas con basura; la memoria no debe crecer sin fin
  const antes = cf.memoria.buffer.byteLength;
  for (let i = 0; i < 300000; i++) { if (cf.eco_texto("t" + i) !== "t" + i) { fallas++; break; } }
  for (let i = 0; i < 300; i++) cf.basura(1000);
  const despues = cf.memoria.buffer.byteLength;
  ver("memoria estable (MiB)", despues - antes < 64 << 20, true);
  ver("tipos en funciones", cf.funciones.includes("eco_texto") && !cf.funciones.some((n) => n.startsWith("__js_")), true);
  return { fallas, casos, antes: (antes / 1048576) | 0, despues: (despues / 1048576) | 0 };
}
