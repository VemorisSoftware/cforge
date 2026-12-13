// c-forge.org — página 404: Igor, el cóndor, forja el número en su yunque.
// Llega flotando, da cuatro martillazos (chispas y temblor), el 404 se
// calienta hasta el blanco y se enfría al naranja de C-Forge. Un clic en el
// yunque vuelve a martillar. Sin dependencias; quieto con reducir movimiento.
//
// Fluidez: el 404, su brillo y Forge van en capas separadas. El brillo ya
// viene difuminado por CSS y solo cambia su opacidad, y cada atributo se
// escribe solo cuando cambia: el navegador no repinta lo que no se movió.
(function () {
  "use strict";
  var caja = document.getElementById("forja404");
  if (!caja) return;
  var $ = function (id) { return document.getElementById(id); };
  var svg = $("f4-mundo"), lienzo = $("f4-chispas"), cx = lienzo.getContext("2d");
  var quieto = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  var lerp = function (a, b, t) { return a + (b - a) * t; };
  var facil = function (t) { return t < .5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2; };
  var limitar = function (v, a, b) { return Math.max(a, Math.min(b, v)); };

  // Escribe un atributo o estilo solo si cambió.
  var previo = new WeakMap();
  function fijar(el, attr, valor) {
    var m = previo.get(el); if (!m) { m = {}; previo.set(el, m); }
    if (m[attr] === valor) return;
    m[attr] = valor;
    if (attr === "opacidad") el.style.opacity = valor; else el.setAttribute(attr, valor);
  }

  // Colores del tema (claro u oscuro).
  function hex(c) {
    var m = /rgba?\((\d+),\s*(\d+),\s*(\d+)/.exec(c);
    if (!m) return c.trim();
    return "#" + [m[1], m[2], m[3]].map(function (n) { return (+n).toString(16).padStart(2, "0"); }).join("");
  }
  function tema() {
    var e = getComputedStyle(document.documentElement), prueba = document.createElement("span");
    document.body.appendChild(prueba);
    prueba.style.color = e.getPropertyValue("--borde-2"); var frio = hex(getComputedStyle(prueba).color);
    prueba.style.color = e.getPropertyValue("--fondo"); var fondo = hex(getComputedStyle(prueba).color);
    prueba.remove();
    return { frio: frio, claro: parseInt(fondo.substr(1, 2), 16) > 128 };
  }
  var T = tema(), nivelPintado = -1;
  new MutationObserver(function () { T = tema(); nivelPintado = -1; }).observe(document.documentElement, { attributes: true, attributeFilter: ["data-tema"] });

  // Rampa de calor: frío → rojo → naranja → amarillo → blanco caliente.
  function mezcla(c1, c2, k) {
    return "#" + [1, 3, 5].map(function (i) {
      return Math.round(lerp(parseInt(c1.substr(i, 2), 16), parseInt(c2.substr(i, 2), 16), k)).toString(16).padStart(2, "0");
    }).join("");
  }
  function calentar(n) {
    n = Math.round(n * 60) / 60;                       // 60 pasos: el color cambia poco a poco, sin repintar cada cuadro
    if (n === nivelPintado) return;
    nivelPintado = n;
    var p = [[0, T.frio, T.frio], [.35, "#b4441b", "#7a2a10"], [.62, "#FF6A32", "#d9531f"], [.82, "#ffb15c", "#FF6A32"],
      [1, T.claro ? "#ffcf4d" : "#fff6d6", T.claro ? "#ff9a2e" : "#ffd25a"]];
    var a = p[0], b = p[p.length - 1];
    for (var i = 0; i < p.length - 1; i++) if (n >= p[i][0] && n <= p[i + 1][0]) { a = p[i]; b = p[i + 1]; }
    var k = (n - a[0]) / Math.max(.0001, b[0] - a[0]);
    $("f4-c1").setAttribute("stop-color", mezcla(a[1], b[1], k));
    $("f4-c2").setAttribute("stop-color", mezcla(a[2], b[2], k));
  }

  // Chispas.
  var W = 0, H = 0, particulas = [], lienzoSucio = false;
  function medir() {
    var r = lienzo.getBoundingClientRect(), dpr = Math.min(1.5, window.devicePixelRatio || 1);   // chispas finas: 1,5x basta y cuesta la mitad que 2x
    W = r.width; H = r.height; lienzo.width = Math.round(W * dpr); lienzo.height = Math.round(H * dpr); cx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }
  window.addEventListener("resize", medir); medir();
  function aLienzo(x, y) {
    var p = svg.createSVGPoint(); p.x = x; p.y = y; p = p.matrixTransform(svg.getScreenCTM());
    var r = lienzo.getBoundingClientRect(); return { x: p.x - r.left, y: p.y - r.top };
  }
  function chispazo(n, fuerza) {
    var o = aLienzo(452, 322), escala = W / 1020;
    for (var i = 0; i < n; i++) {
      var a = -Math.PI / 2 + (Math.random() - .5) * 2.7, v = (2.5 + Math.random() * 6.5) * fuerza * escala;
      particulas.push({ x: o.x, y: o.y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, vida: 1, dec: .014 + Math.random() * .02, r: (1 + Math.random() * 2) * escala });
    }
  }
  function dibujarChispas(dt) {
    if (!particulas.length) { if (lienzoSucio) { cx.clearRect(0, 0, W, H); lienzoSucio = false; } return; }
    cx.clearRect(0, 0, W, H); lienzoSucio = true;
    var g = .17 * (W / 1020) * dt;
    cx.lineCap = "round";
    for (var i = particulas.length - 1; i >= 0; i--) {
      var p = particulas[i];
      p.vy += g; p.vx *= Math.pow(.985, dt); p.x += p.vx * dt; p.y += p.vy * dt; p.vida -= p.dec * dt;
      if (p.vida <= 0) { particulas.splice(i, 1); continue; }
      cx.strokeStyle = T.claro ? "rgba(232," + (90 + p.vida * 90 | 0) + ",30," + p.vida.toFixed(2) + ")" : "rgba(255," + (170 + p.vida * 85 | 0) + "," + (70 + p.vida * 120 | 0) + "," + p.vida.toFixed(2) + ")";
      cx.lineWidth = p.r;
      cx.beginPath(); cx.moveTo(p.x, p.y); cx.lineTo(p.x - p.vx * 2.2, p.y - p.vy * 2.2); cx.stroke();
    }
  }

  // Igor (antes Forge): el cuerpo y el martillo.
  var forge = $("f4-forge"), cuerpo = $("f4-cuerpo"), martillo = $("f4-martillo"), numero = $("f4-numero"), brillo = $("f4-brillo");
  var pupilas = caja.querySelectorAll(".f4-pupila"), ojos = caja.querySelectorAll(".f4-ojo"), felicesG = $("f4-felices");
  var raton = null;
  window.addEventListener("pointermove", function (e) {
    var p = svg.createSVGPoint(); p.x = e.clientX; p.y = e.clientY; raton = p.matrixTransform(svg.getScreenCTM().inverse());
  }, { passive: true });
  function mirar(x, y, px) {
    var dx = limitar((x - px - 112) / 260, -1, 1), dy = limitar((y - 307) / 200, -1, 1);
    var tr = "translate(" + ((dx + 1) * 9).toFixed(1) + " " + ((dy + 1) * 9).toFixed(1) + ")";
    for (var i = 0; i < pupilas.length; i++) fijar(pupilas[i], "transform", tr);
  }
  function felices(si) {
    fijar(felicesG, "opacity", si ? 1 : 0);
    for (var i = 0; i < ojos.length; i++) fijar(ojos[i], "opacity", si ? 0 : 1);
  }
  // Parpadeo: el ojo se cierra hacia su centro y las pupilas se esconden.
  function parpadear(t) {
    var cerrado = t > 1.5 && (t % 4.3) < .13;
    for (var i = 0; i < ojos.length; i++) {
      var blanco = ojos[i].firstElementChild;
      fijar(blanco, "y", cerrado ? 305 : 288); fijar(blanco, "height", cerrado ? 4 : 38);
      fijar(blanco.nextElementSibling, "opacity", cerrado ? 0 : 1);
    }
  }

  var GOLPES = [1.9, 2.75, 3.6, 4.45], golpes = 0, extra = -1, ultimoExtra = -10;
  var t0 = performance.now(), anterior = t0;
  var ahora = function () { return (performance.now() - t0) / 1000; };
  caja.addEventListener("click", function () { if (ahora() > 5.2 && extra < 0) extra = ahora() + .4; });

  function golpear(n, fuerza) {
    chispazo(n, fuerza);
    // Temblor con la API de animaciones: corre en el compositor y no fuerza un recálculo de la página.
    if (caja.animate) caja.animate([{ transform: "translate(0,0)" }, { transform: "translate(-3px,2px)" }, { transform: "translate(3px,-1px)" }, { transform: "translate(-2px,1px)" }, { transform: "translate(0,0)" }], { duration: 260, easing: "cubic-bezier(.36,.07,.19,.97)" });
  }

  function cuadro(ms) {
    var dt = limitar((ms - anterior) / 16.67, .2, 3); anterior = ms;   // las chispas avanzan igual a 60 o 120 Hz
    var t = quieto ? 30 : ahora();

    // Llega flotando y queda suspendido sobre su sombra.
    var x = lerp(30, 150, facil(limitar(t / 1.2, 0, 1)));
    fijar(forge, "transform", "translate(" + x.toFixed(1) + " 0)");
    fijar(forge, "opacity", limitar(t / .5, 0, 1).toFixed(2));
    var flota = (-8 + Math.sin(t * 2.4) * 4).toFixed(1);
    fijar(cuerpo, "transform", "translate(0 " + flota + ")");

    // Martillazos: en reposo arriba a la derecha (no tapa la cara), carga y golpea.
    var ang = 10, lista = GOLPES.concat(extra > 0 ? [extra] : []);
    for (var i = 0; i < lista.length; i++) {
      var d = t - lista[i];
      if (d > -.55 && d < -.3) ang = lerp(10, -25, facil((d + .55) / .25));
      else if (d >= -.3 && d < 0) ang = lerp(-25, 75, Math.pow((d + .3) / .3, 2.2));
      else if (d >= 0 && d < .4) ang = lerp(75, 10, facil(d / .4));
    }
    fijar(martillo, "transform", "translate(0 " + flota + ") rotate(" + ang.toFixed(1) + " 172 326)");
    while (!quieto && golpes < GOLPES.length && t >= GOLPES[golpes]) { golpes++; golpear(40 + golpes * 20, .8 + golpes * .14); }
    if (extra > 0 && t >= extra) { golpear(80, 1.25); ultimoExtra = t; extra = -1; }

    // El 404 se calienta con cada golpe y luego se enfría al naranja.
    var g = quieto ? GOLPES.length : golpes;
    fijar(numero, "opacity", limitar(g / 4 + .05, 0, 1).toFixed(2));
    var nivel = g === 0 ? 0 : .3 + g * .175;
    if (g === GOLPES.length) nivel = quieto ? .62 : lerp(1, .62, facil(limitar((t - 4.7) / 3.2, 0, 1)));
    if (t - ultimoExtra < 1.6) nivel = Math.max(nivel, lerp(1, .62, (t - ultimoExtra) / 1.6));
    calentar(nivel);
    fijar(brillo, "opacidad", (limitar((nivel - .45) / .55, 0, 1) * (T.claro ? .55 : .8)).toFixed(2));

    // Mira el yunque mientras trabaja; después sigue el puntero.
    if (t > 5.2 && raton) mirar(raton.x, raton.y, x); else mirar(452, 330, x);
    var contento = !quieto && t > 4.9 && t < 6.3;
    felices(contento);
    if (!contento) parpadear(t);

    dibujarChispas(dt);
    if (!quieto) requestAnimationFrame(cuadro);
  }
  requestAnimationFrame(cuadro);
})();
