// c-forge.org — página 404: Igor, el cóndor de C-Forge, sentado en una nube, pesca el 404 con su caña.
// El 404 es texto de verdad (nítido, se puede seleccionar con el lector); Igor y la caña van en un lienzo encima.
// Al entrar, Igor recoge el hilo y el 404 sube balanceándose. Un clic en el 404 y se suelta; Igor lo vuelve a pescar.
(function () {
  "use strict";
  var h1 = document.querySelector(".pesca-404"), lienzo = document.querySelector(".pesca-lienzo");
  if (!h1 || !lienzo || !window.Igor) return;
  // La 404 siempre parte desde arriba (sin recordar dónde quedó la página al recargar)
  try { if ("scrollRestoration" in history) history.scrollRestoration = "manual"; } catch (e) {}
  if (!location.hash) window.scrollTo(0, 0);
  var ctx = lienzo.getContext("2d"), quieto = Igor.quieto, SPR = {};
  var dpr = 1, S = 4;   // S: pixeles del dispositivo por pixel de Igor (entero, para que se vea nítido)
  function oscuro() { var t = document.documentElement.getAttribute("data-tema"); if (t) return t === "oscuro"; try { return matchMedia("(prefers-color-scheme: dark)").matches; } catch (e) { return false; } }
  function medir() {
    dpr = window.devicePixelRatio || 1;
    lienzo.width = Math.round(innerWidth * dpr); lienzo.height = Math.round(innerHeight * dpr);
    S = Math.max(2, Math.round((innerWidth < 640 ? 3 : 4) * dpr));
    ctx.imageSmoothingEnabled = false;
  }
  // El 404 cuelga del anzuelo: baja (dy) y se balancea (ang)
  var dy = 0, vy = 0, ang = 0, va = 0, fase = "sube", reloj = 0, tiron = 0;
  function base() { var r = h1.getBoundingClientRect(), t = h1.style.transform; return r; }
  function lugares() {
    h1.style.transform = "none"; var r = h1.getBoundingClientRect(); aplicar();
    var gancho = { x: r.left + r.width / 2, y: r.top + scrollY };
    var chico = innerWidth < 640;
    var px = S / dpr;                       // tamaño de un pixel de Igor en CSS
    var igor = { x: gancho.x - (chico ? 120 : 230), y: gancho.y - (chico ? 150 : 175) };
    var punta = { x: gancho.x, y: gancho.y - (chico ? 165 : 205) };
    return { g: gancho, i: igor, p: punta, px: px };
  }
  function aplicar() { h1.style.transform = "translateY(" + dy.toFixed(1) + "px) rotate(" + ang.toFixed(4) + "rad)"; }
  function soltar() { if (fase !== "colgando") return; fase = "cae"; reloj = 0; vy = 0; }
  h1.addEventListener("click", soltar);
  h1.setAttribute("tabindex", "0"); h1.setAttribute("role", "button");
  h1.addEventListener("keydown", function (e) { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); soltar(); } });

  function paso(dt) {
    reloj += dt;
    if (fase === "sube") {
      // Igor recoge el hilo: el 404 sube desde abajo con una curva suave
      var u = Math.min(1, reloj / 1.6), k = 1 - Math.pow(1 - u, 3);
      dy = (1 - k) * inicio; tiron = 1;
      if (u >= 1) { fase = "colgando"; reloj = 0; va = 0.9; }
    } else if (fase === "cae") {
      vy += 1600 * dt; dy += vy * dt; tiron = 0;
      if (dy > Math.min(innerHeight * 0.45, 360)) { fase = "sube"; reloj = 0; inicio = dy; }
    } else { tiron = Math.max(0, tiron - dt * 1.5); }
    // péndulo amortiguado
    var g = 9;
    va += (-g * Math.sin(ang)) * dt - va * 0.9 * dt;
    if (fase === "sube") va += Math.sin(reloj * 7) * 0.15 * dt;
    ang += va * dt;
    aplicar();
  }
  var inicio = Math.min(innerHeight * 0.5, 420);

  function dibujar(t) {
    ctx.clearRect(0, 0, lienzo.width, lienzo.height);
    var L = lugares(), oy = scrollY;
    var noche = oscuro();
    // la nube (pixeles grandes y parejos, del mismo tamaño que los de Igor)
    var bx = Math.round(L.i.x * dpr / S) * S, by = Math.round((L.i.y - oy) * dpr / S) * S + Math.round(Math.sin(t / 900) * 1.4) * S;
    function P(x, y, w, h, c) { ctx.fillStyle = c; ctx.fillRect(bx + x * S, by + y * S, w * S, h * S); }
    var nube = noche ? "#5e5d59" : "#ffffff", nube2 = noche ? "#3d3d3a" : "#e8e6dc";
    P(-4, 22, 36, 5, nube); P(-1, 19, 12, 3, nube); P(13, 18, 14, 4, nube); P(-6, 24, 40, 2, nube); P(-4, 27, 36, 1, nube2); P(0, 26, 30, 1, nube2);
    // Igor, sentado en la nube, de frente al 404
    var spr = SPR[fase === "sube" || tiron > 0.3 ? "estado-exito" : "traje-clasico"];
    if (spr) Igor.dibujar(ctx, spr, bx, by - 2 * S, S, t, { quieto: quieto, contorno: noche ? Igor.CONTORNO : null });
    // la caña, de la mano de Igor a la punta, pixel a pixel
    var mx = bx + 21 * S, my = by + 12 * S;
    var tx = Math.round(L.p.x * dpr), ty = Math.round((L.p.y - oy) * dpr) + Math.round(tiron * Math.sin(t / 70) * 2) * S;
    var n = Math.max(Math.abs(tx - mx), Math.abs(ty - my)) / S;
    for (var i = 0; i <= n; i++) { var u = i / n; ctx.fillStyle = u < 0.25 ? "#5e3d22" : "#8a5a34"; ctx.fillRect(Math.round((mx + (tx - mx) * u) / S) * S, Math.round((my + (ty - my) * u) / S) * S, S, S); }
    ctx.fillStyle = "#5e5d59"; ctx.fillRect(mx - S, my - S, S * 3, S * 3);
    // el hilo, fino y nítido, de la punta al anzuelo en el 404
    var gx = (L.g.x + Math.sin(ang) * 0) * dpr, gy = (L.g.y - oy + dy) * dpr;
    ctx.strokeStyle = noche ? "rgba(250,249,245,.55)" : "rgba(20,20,19,.45)"; ctx.lineWidth = Math.max(1, Math.round(dpr));
    ctx.beginPath(); ctx.moveTo(tx + S / 2, ty + S / 2);
    var sag = fase === "cae" ? 0 : 6 * dpr;
    ctx.quadraticCurveTo((tx + gx) / 2 + sag, (ty + gy) / 2, gx, gy - 6 * dpr); ctx.stroke();
    // el anzuelo
    ctx.strokeStyle = noche ? "#b0aea5" : "#5e5d59"; ctx.lineWidth = 2 * dpr;
    ctx.beginPath(); ctx.moveTo(gx, gy - 6 * dpr); ctx.lineTo(gx, gy + 2 * dpr); ctx.arc(gx - 4 * dpr, gy + 2 * dpr, 4 * dpr, 0, Math.PI * 0.9); ctx.stroke();
  }
  var t0 = 0;
  function cuadro(t) { var dt = Math.min(0.05, (t - t0) / 1000 || 0.016); t0 = t; paso(dt); dibujar(t); requestAnimationFrame(cuadro); }
  medir();
  addEventListener("resize", function () { medir(); if (quieto) dibujar(0); });
  addEventListener("scroll", function () { if (quieto) dibujar(0); }, { passive: true });
  try { new MutationObserver(function () { if (quieto) dibujar(0); }).observe(document.documentElement, { attributes: true, attributeFilter: ["data-tema"] }); } catch (e) {}
  if (!quieto) { dy = inicio; aplicar(); }
  Promise.all(["traje-clasico", "estado-exito"].map(function (n) { return Igor.cargar(n).then(function (s) { SPR[n] = s; }); })).then(function () {
    if (quieto) { fase = "colgando"; dy = 0; ang = 0; aplicar(); dibujar(0); return; }
    requestAnimationFrame(cuadro);
  });
})();
