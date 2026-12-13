// c-forge.org — página 404: Igor, el cóndor de C-Forge, pesca en un lago de la cordillera.
// Tira de la caña y saca un 404 del agua. Un clic en el lago y vuelve a lanzar: puede salir otra cosa.
// Todo en pixeles enteros del dispositivo; con movimiento reducido queda la escena quieta con el 404 colgando.
(function () {
  "use strict";
  var caja = document.getElementById("pesca404");
  if (!caja || !window.Igor) return;
  var lienzo = caja.querySelector("canvas"), ctx = lienzo.getContext("2d"), aviso = caja.querySelector(".pesca-captura");
  var quieto = Igor.quieto;
  var W = 200, H = 110, AGUA = 70, E = 2;
  function oscuro() { var t = document.documentElement.getAttribute("data-tema"); if (t) return t === "oscuro"; try { return matchMedia("(prefers-color-scheme: dark)").matches; } catch (e) { return false; } }
  function azar(a, b) { return a + Math.random() * (b - a); }
  function medir() {
    var dpr = window.devicePixelRatio || 1, w = Math.min(caja.clientWidth || 600, 900);
    E = Math.max(1, Math.floor(w * dpr / W)); lienzo.width = W * E; lienzo.height = H * E;
    lienzo.style.width = (W * E / dpr) + "px"; lienzo.style.height = (H * E / dpr) + "px"; ctx.imageSmoothingEnabled = false;
  }
  function R(x, y, w, h, c) { if (w <= 0 || h <= 0) return; ctx.fillStyle = c; ctx.fillRect(Math.round(x) * E, Math.round(y) * E, Math.round(w) * E, Math.round(h) * E); }
  function linea(x0, y0, x1, y1, c) { var n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1); for (var i = 0; i <= n; i++) R(Math.round(x0 + (x1 - x0) * i / n), Math.round(y0 + (y1 - y0) * i / n), 1, 1, c); }
  function curva(x0, y0, x1, y1, caida, c) { var n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0), 1) * 2; for (var i = 0; i <= n; i++) { var u = i / n; R(Math.round(x0 + (x1 - x0) * u), Math.round(y0 + (y1 - y0) * u + Math.sin(Math.PI * u) * caida), 1, 1, c); } }

  var P = {
    dia: { cielo: ["#5b9bd5", "#8fb8f0", "#cfe3f7"], m1: "#a9bedc", m2: "#7f9cc6", nieve: "#ffffff", agua: ["#4f86c6", "#3f74b4", "#2f63b3"], brillo: "#cfe3f7", muelle: "#8a5a34", muelle2: "#5e3d22", muelle3: "#a8744a", pasto: "#5d9150", pasto2: "#6faa5e" },
    noche: { cielo: ["#0f1a33", "#162746", "#1f3f73"], m1: "#2a4571", m2: "#20375c", nieve: "#cfdcec", agua: ["#1b3360", "#162b52", "#10213f"], brillo: "#8fb8f0", muelle: "#6b4628", muelle2: "#4a2f1a", muelle3: "#8a5a34", pasto: "#2f5a2f", pasto2: "#3f6b3a" }
  };
  var NARANJA = "#ff6a32", NARANJA2 = "#c2410c", TINTA = "#141413";
  var DIGITOS = { "4": ["10001", "10001", "10001", "11111", "00001", "00001", "00001"], "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"] };

  // Lo que puede salir del agua
  var PRESAS = [
    { id: "404", p: 6, es: "¡Un 404!", w: 51, h: 21 },
    { id: "bota", p: 1, es: "Una bota vieja.", w: 14, h: 14 },
    { id: "pez", p: 2, es: "Un pez. Lo devuelve al agua.", w: 18, h: 9 },
    { id: "llaves", p: 1, es: "Unas llaves { } de otro lenguaje.", w: 22, h: 12 }
  ];
  function elegir() { var t = 0, i; PRESAS.forEach(function (x) { t += x.p; }); var r = Math.random() * t; for (i = 0; i < PRESAS.length; i++) { r -= PRESAS[i].p; if (r <= 0) return PRESAS[i]; } return PRESAS[0]; }
  function dibujaPresa(p, cx, top, alfa) {
    var x = Math.round(cx - p.w / 2), y = Math.round(top);
    if (alfa !== undefined) ctx.globalAlpha = alfa;
    if (p.id === "404") {
      "404".split("").forEach(function (d, k) {
        var g = DIGITOS[d];
        for (var f = 0; f < 7; f++) for (var c = 0; c < 5; c++) if (g[f][c] === "1") { R(x + k * 18 + c * 3, y + f * 3, 3, 3, NARANJA); R(x + k * 18 + c * 3, y + f * 3 + 2, 3, 1, NARANJA2); }
      });
    } else if (p.id === "bota") {
      R(x + 2, y, 7, 10, "#5e3d22"); R(x + 2, y + 9, 12, 5, "#5e3d22"); R(x + 3, y + 1, 5, 1, "#8a5a34"); R(x + 2, y + 13, 12, 1, "#2a1a0e"); R(x + 10, y + 10, 3, 1, "#8a5a34");
    } else if (p.id === "pez") {
      R(x + 3, y + 2, 11, 5, "#8fb8f0"); R(x + 5, y + 1, 7, 7, "#8fb8f0"); R(x + 14, y + 1, 3, 2, "#5b9bd5"); R(x + 14, y + 6, 3, 2, "#5b9bd5"); R(x + 14, y + 3, 2, 3, "#5b9bd5");
      R(x + 5, y + 3, 1, 1, TINTA); R(x + 2, y + 4, 2, 1, "#5b9bd5"); R(x + 8, y + 5, 4, 1, "#cfe3f7");
    } else if (p.id === "llaves") {
      var c2 = "#d1cfc5"; R(x, y + 1, 2, 10, c2); R(x + 2, y, 2, 2, c2); R(x + 2, y + 10, 2, 2, c2); R(x - 2, y + 5, 2, 2, c2);
      R(x + 20, y + 1, 2, 10, c2); R(x + 18, y, 2, 2, c2); R(x + 18, y + 10, 2, 2, c2); R(x + 22, y + 5, 2, 2, c2);
      R(x + 8, y + 5, 6, 2, "#87867f");
    }
    ctx.globalAlpha = 1;
  }

  // ── Estado ──
  var SPR = {}, fase = "espera", reloj = 0, presa = PRESAS[0], subida = 0, vaiven = 0, ondas = [], gotas = [], primera = true;
  var CANA = { x: 66, y: 60 }, PUNTA = { x: 122, y: 22 }, BOYA = { x: 140, y: AGUA };
  function lanzar() {
    if (fase === "lanza" || fase === "espera" && reloj < 0.5) return;
    if (fase === "colgando" || fase === "sube") { salpicar(PUNTA.x, AGUA, 10); }
    fase = "lanza"; reloj = 0; aviso.textContent = "";
  }
  function salpicar(x, y, n) { for (var i = 0; i < n; i++) gotas.push({ x: x + azar(-4, 4), y: y, vx: azar(-14, 14), vy: -azar(14, 34), v: azar(0.5, 0.9) }); ondas.push({ x: x, r: 1 }); }
  function paso(dt) {
    reloj += dt;
    if (fase === "lanza" && reloj > 0.6) { fase = "espera"; reloj = 0; ondas.push({ x: BOYA.x, r: 1 }); }
    else if (fase === "espera") {
      if (Math.random() < dt * 0.6) ondas.push({ x: BOYA.x, r: 1 });
      if (reloj > (primera ? 1.4 : azar(1.6, 2.6))) { fase = "pica"; reloj = 0; primera = false; }
    } else if (fase === "pica" && reloj > 0.7) { fase = "sube"; reloj = 0; presa = elegir(); salpicar(BOYA.x, AGUA, 14); }
    else if (fase === "sube") { subida = Math.min(1, reloj / 0.9); if (subida >= 1) { fase = "colgando"; reloj = 0; vaiven = 1; aviso.textContent = presa.es; if (presa.id === "pez") setTimeout(function () { if (fase === "colgando" && presa.id === "pez") lanzar(); }, 2600); } }
    else if (fase === "colgando") vaiven = Math.max(0.08, vaiven - dt * 0.25);
    ondas.forEach(function (o) { o.r += dt * 10; }); ondas = ondas.filter(function (o) { return o.r < 16; });
    gotas.forEach(function (g) { g.v -= dt; g.vy += 90 * dt; g.x += g.vx * dt; g.y += g.vy * dt; }); gotas = gotas.filter(function (g) { return g.v > 0 && g.y < AGUA + 2; });
  }

  function dibujar(t) {
    var p = oscuro() ? P.noche : P.dia, noche = p === P.noche;
    // cielo
    R(0, 0, W, 24, p.cielo[0]); R(0, 24, W, 24, p.cielo[1]); R(0, 48, W, AGUA - 48, p.cielo[2]);
    if (noche) { var s = 3; for (var i = 0; i < 40; i++) { s = (s * 9301 + 49297) % 233280; var sx = s % W; s = (s * 9301 + 49297) % 233280; R(sx, s % 46, 1, 1, Math.sin(t / 500 + i) > 0.6 ? "#ffffff" : "#8fb8f0"); } R(170, 8, 6, 6, "#e9e4d4"); R(172, 7, 5, 6, p.cielo[0]); }
    else { R(28, 10, 8, 8, "#faf9f5"); R(27, 11, 10, 6, "#faf9f5"); }
    [[30, 16, 16], [110, 10, 12], [160, 22, 14]].forEach(function (n, k) { var x = Math.round(((n[0] + t / (300 + k * 120)) % (W + 30)) - 15); var c = noche ? "#24406e" : "#faf9f5"; R(x, n[1], n[2], 3, c); R(x + 3, n[1] - 2, n[2] - 6, 2, c); });
    // cordillera
    for (var x = 0; x < W; x++) {
      var a = Math.round(Math.max(30 - Math.abs(x - 46) * 0.75, 38 - Math.abs(x - 132) * 0.7, 24 - Math.abs(x - 188) * 0.8, 0));
      var b = Math.round(Math.max(16 - Math.abs(x - 80) * 0.5, 18 - Math.abs(x - 170) * 0.45, 10));
      if (a > 0) { R(x, AGUA - a, 1, a, p.m1); if (a > 22) R(x, AGUA - a, 1, Math.min(5, a - 22), p.nieve); }
      R(x, AGUA - b, 1, b, p.m2);
    }
    // el agua, con el reflejo de la cordillera
    R(0, AGUA, W, 14, p.agua[0]); R(0, AGUA + 14, W, 14, p.agua[1]); R(0, AGUA + 28, W, H - AGUA - 28, p.agua[2]);
    for (var x2 = 0; x2 < W; x2 += 2) { var rb = Math.round(Math.max(16 - Math.abs(x2 - 80) * 0.5, 18 - Math.abs(x2 - 170) * 0.45, 10) * 0.5); R(x2, AGUA, 2, rb, p.m2); }
    for (var k = 0; k < 16; k++) { var bx = (k * 37 + Math.floor(t / 400) * (k % 3 ? 1 : -1) * 2) % W, by = AGUA + 6 + (k * 13) % 34; R((bx + W) % W, by, 4 + (k % 3) * 2, 1, p.brillo); }
    // el reflejo de lo que cuelga
    // la orilla y el muelle
    R(0, AGUA - 3, 26, 3, p.pasto); R(0, AGUA - 4, 22, 1, p.pasto2); R(0, AGUA, 18, 6, p.pasto);
    R(0, 72, 76, 3, p.muelle); R(0, 72, 76, 1, p.muelle3); for (var t2 = 0; t2 < 76; t2 += 7) R(t2, 72, 1, 3, p.muelle2);
    [8, 36, 66].forEach(function (px) { R(px, 75, 3, H - 75, p.muelle2); R(px, 75 + Math.round(Math.sin(t / 600 + px) * 1) + 6, 3, 1, p.brillo); });
    R(52, 66, 10, 6, "#87867f"); R(52, 66, 10, 1, "#b0aea5"); R(54, 68, 2, 2, "#5e5d59");
    // Igor, sentado al final del muelle
    var spr = SPR[fase === "sube" || (fase === "colgando" && reloj < 1.4) ? "estado-exito" : fase === "pica" ? "estado-pensando" : "traje-clasico"];
    if (spr) Igor.dibujar(ctx, spr, (68 - 14) * E, (72 - 20) * E, E, t, { quieto: quieto, contorno: noche ? Igor.CONTORNO : null });
    // la caña
    var tiron = fase === "pica" ? Math.round(Math.sin(t / 60) * 2) : fase === "lanza" ? Math.round(-6 * Math.sin(Math.PI * Math.min(1, reloj / 0.6))) : 0;
    var px2 = PUNTA.x, py2 = PUNTA.y + tiron;
    linea(CANA.x, CANA.y, px2, py2, p.muelle2); linea(CANA.x, CANA.y - 1, Math.round((CANA.x + px2) / 2), Math.round((CANA.y + py2) / 2) - 1, p.muelle3);
    R(CANA.x + 2, CANA.y - 3, 3, 3, "#5e5d59");
    var hilo = noche ? "#cfdcec" : "#3d3d3a";
    if (fase === "espera" || fase === "pica" || fase === "lanza") {
      var by2 = AGUA - 1 + (fase === "pica" ? (Math.floor(t / 120) % 2 ? 2 : 0) : Math.round(Math.sin(t / 400)));
      if (fase !== "lanza" || reloj > 0.35) { curva(px2, py2, BOYA.x, by2, 6, hilo); R(BOYA.x - 1, by2 - 2, 3, 2, "#faf9f5"); R(BOYA.x - 1, by2, 3, 1, NARANJA); }
    } else {
      var u = fase === "sube" ? subida : 1, top = AGUA + 6 - u * (AGUA + 6 - (PUNTA.y + 9)), sw = Math.sin(t / 380) * 6 * vaiven;
      var cx = px2 + sw;
      linea(px2, py2, cx, top - 2, hilo); R(cx - 1, top - 3, 3, 2, "#b0aea5");
      // la presa y su reflejo en el agua
      dibujaPresa(presa, cx, top);
      if (top + presa.h < AGUA) { ctx.save(); ctx.translate(0, (AGUA * 2) * E); ctx.scale(1, -1); dibujaPresa(presa, cx, top, 0.25); ctx.restore(); R(0, AGUA, 0, 0, "#000"); }
      if (fase === "sube" && Math.random() < 0.6) gotas.push({ x: cx + azar(-presa.w / 2, presa.w / 2), y: top + presa.h, vx: 0, vy: 6, v: 0.6 });
    }
    // ondas y gotas
    ondas.forEach(function (o) { var r = Math.round(o.r); ctx.globalAlpha = Math.max(0, 1 - o.r / 16); R(o.x - r, AGUA + 1, r * 2, 1, p.brillo); R(o.x - r + 2, AGUA + 2, Math.max(0, r * 2 - 4), 1, p.agua[0]); ctx.globalAlpha = 1; });
    gotas.forEach(function (g) { R(g.x, g.y, 1, 1, p.brillo); });
  }

  var t0 = 0;
  function cuadro(t) { var dt = Math.min(0.05, (t - t0) / 1000 || 0.016); t0 = t; paso(dt); dibujar(t); requestAnimationFrame(cuadro); }
  caja.addEventListener("click", lanzar);
  caja.addEventListener("keydown", function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); lanzar(); } });
  medir(); window.addEventListener("resize", function () { medir(); if (quieto) dibujar(0); });
  try { new MutationObserver(function () { if (quieto) dibujar(0); }).observe(document.documentElement, { attributes: true, attributeFilter: ["data-tema"] }); } catch (e) {}
  Promise.all(["traje-clasico", "estado-exito", "estado-pensando"].map(function (n) { return Igor.cargar(n).then(function (s) { SPR[n] = s; }); })).then(function () {
    if (quieto) { fase = "colgando"; presa = PRESAS[0]; vaiven = 0; aviso.textContent = presa.es; dibujar(0); return; }
    requestAnimationFrame(cuadro);
  });
})();
