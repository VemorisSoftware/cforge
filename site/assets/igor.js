// c-forge.org — Igor, el cóndor de C-Forge, dibujado en un lienzo.
// Lee los SVG de /assets/igor/ (2 cuadros de 28×24) y las hojas de caminar y volar (4 cuadros, en JSON),
// y los pinta pixel a pixel: así cada escena puede moverlo, darlo vuelta, ponerle sombrero o contorno.
(function () {
  "use strict";
  var cache = {};
  var quieto = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  var CABEZA = "#8E5A55";

  function deSvg(texto) {
    var doc = new DOMParser().parseFromString(texto, "image/svg+xml");
    var grupos = doc.getElementsByTagName("g");
    var a = [], b = [], dur = 1, tipo = "t";
    for (var i = 0; i < grupos.length; i++) {
      var g = grupos[i], cl = g.getAttribute("class") || "";
      var m = /animation-duration:\s*([\d.]+)s/.exec(g.getAttribute("style") || "");
      if (m) dur = parseFloat(m[1]);
      if (cl === "ta" || cl === "ba") tipo = cl.charAt(0);
      var lista = cl === "ta" || cl === "ba" ? a : cl === "tb" || cl === "bb" ? b : null;
      if (!lista) continue;
      var rs = g.getElementsByTagName("rect");
      for (var k = 0; k < rs.length; k++) {
        var r = rs[k];
        lista.push({ x: +r.getAttribute("x"), y: +r.getAttribute("y"), w: +r.getAttribute("width"), h: +r.getAttribute("height"), c: (r.getAttribute("fill") || "").toUpperCase() });
      }
    }
    return preparar({ cuadros: [a, b], dur: dur, tipo: tipo });
  }
  function deJson(d) {
    return preparar({ cuadros: d.cuadros.map(function (c) { return c.map(function (r) { return { x: r[0], y: r[1], w: r[2], h: r[3], c: r[4].toUpperCase() }; }); }), ms: d.ms, tipo: "hoja" });
  }
  // Dónde queda la cabeza en cada cuadro: sirve para que el sombrero siga a la cabeza al caminar o volar.
  function preparar(s) {
    s.cabeza = s.cuadros.map(function (c) {
      var x = 99, y = 99;
      c.forEach(function (r) { if (r.c === CABEZA) { x = Math.min(x, r.x); y = Math.min(y, r.y); } });
      return { x: x, y: y };
    });
    return s;
  }

  function cargar(nombre) {
    if (!cache[nombre]) {
      var hoja = nombre === "caminando" || nombre === "volando";
      cache[nombre] = fetch("/assets/igor/" + nombre + (hoja ? ".json?v=1" : ".svg?v=2")).then(function (r) { return hoja ? r.json() : r.text(); }).then(hoja ? deJson : deSvg);
    }
    return cache[nombre];
  }

  // Qué cuadro toca en el instante t (ms).
  function indice(s, t, opc) {
    if (opc && opc.cuadro !== undefined) return opc.cuadro === "a" ? 0 : opc.cuadro === "b" ? 1 : opc.cuadro;
    if (quieto || (opc && opc.quieto)) return 0;
    if (s.tipo === "hoja") return Math.floor(t / s.ms) % s.cuadros.length;
    var f = ((t / 1000) % s.dur) / s.dur;
    return s.tipo === "t" ? (f < 0.5 ? 0 : 1) : (f < 0.92 ? 0 : 1);
  }

  // Lo que un traje le agrega a la cabeza (gorro, casco, corona…): lo que no está en el Igor clásico, cerca de la cabeza.
  function accesorio(traje, clasico) {
    var base = {};
    clasico.cuadros[0].forEach(function (r) { base[r.x + "," + r.y + "," + r.w + "," + r.c] = 1; });
    var r0 = traje.cabeza[0];
    return traje.cuadros[0].filter(function (r) { return !base[r.x + "," + r.y + "," + r.w + "," + r.c] && r.y <= r0.y + 3 && r.x >= 6 && r.x <= 22 && r.c !== CABEZA; })
      .map(function (r) { return { x: r.x - r0.x, y: r.y - r0.y, w: r.w, h: r.h, c: r.c }; });
  }

  // Dibuja el sprite con su esquina en (x, y) del lienzo y P pixeles por celda.
  // opc: { cuadro, quieto, sin: ["#COLOR"], solo: ["#COLOR"], contorno: "#color", voltear: bool, sombrero: [rects de accesorio] }
  function dibujar(ctx, s, x, y, P, t, opc) {
    opc = opc || {};
    var i = indice(s, t, opc), rects = s.cuadros[i];
    var sin = opc.sin || [], solo = opc.solo || null;
    function ok(r) { return sin.indexOf(r.c) < 0 && (!solo || solo.indexOf(r.c) >= 0); }
    function px(r) { return opc.voltear ? 28 - r.x - r.w : r.x; }
    var extra = [];
    if (opc.sombrero) {
      var cab = s.cabeza[i];
      extra = opc.sombrero.map(function (r) { return { x: r.x + cab.x, y: r.y + cab.y, w: r.w, h: r.h, c: r.c }; });
    }
    var todos = rects.filter(ok).concat(extra);
    if (opc.contorno) {
      ctx.fillStyle = opc.contorno;
      todos.forEach(function (r) {
        ctx.fillRect(x + (px(r) - 1) * P, y + r.y * P, (r.w + 2) * P, r.h * P);
        ctx.fillRect(x + px(r) * P, y + (r.y - 1) * P, r.w * P, (r.h + 2) * P);
      });
    }
    todos.forEach(function (r) { ctx.fillStyle = r.c; ctx.fillRect(x + px(r) * P, y + r.y * P, r.w * P, r.h * P); });
  }

  function oscuro() { try { return window.matchMedia("(prefers-color-scheme: dark)").matches; } catch (e) { return false; } }

  window.Igor = { cargar: cargar, dibujar: dibujar, accesorio: accesorio, quieto: quieto, oscuro: oscuro, CONTORNO: "#4a4945" };
})();
