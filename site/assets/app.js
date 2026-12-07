// c-forge.org — interacciones mínimas, sin dependencias.
(function () {
  "use strict";
  document.documentElement.classList.add("js");
  var sinMovimiento = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // Sistema del visitante: windows, macos, linux o null (móviles y otros).
  var ua = navigator.userAgent;
  var soVisitante = /Android|iPhone|iPad/.test(ua) ? null : /Windows/.test(ua) ? "windows" : /Mac/.test(ua) ? "macos" : /Linux/.test(ua) ? "linux" : null;
  var promptTerm = soVisitante === "windows" ? "PS> " : "$ ";
  var cmdSh = "curl -fsSL https://c-forge.org/install.sh | sh", cmdPs = "irm https://c-forge.org/install.ps1 | iex";

  // Inicio: en Windows, el comando de PowerShell.
  if (soVisitante === "windows") {
    document.querySelectorAll("[data-comando-so]").forEach(function (c) {
      var pr = c.querySelector(".prompt"), co = c.querySelector("code"), bo = c.querySelector(".copiar");
      if (pr) pr.textContent = "PS>";
      if (co) co.textContent = cmdPs;
      if (bo) bo.setAttribute("data-copiar", cmdPs);
    });
  }

  // Aparición al hacer scroll
  var revelar = document.querySelectorAll(".r");
  if ("IntersectionObserver" in window && !sinMovimiento) {
    var io = new IntersectionObserver(function (entradas) {
      entradas.forEach(function (e) {
        if (e.isIntersecting) { e.target.classList.add("on"); io.unobserve(e.target); }
      });
    }, { threshold: 0.05, rootMargin: "0px 0px -30px 0px" });
    var alto = window.innerHeight;
    revelar.forEach(function (el, i) {
      if (el.getBoundingClientRect().top < alto) { el.classList.add("on"); return; }
      el.style.transitionDelay = (i % 4) * 0.04 + "s"; io.observe(el);
    });
    setTimeout(function () { revelar.forEach(function (e) { e.classList.add("on"); }); }, 4000);
  } else {
    revelar.forEach(function (e) { e.classList.add("on"); });
  }

  // Terminal animada: escenas del HTML (data-escenas); el panel lateral cambia de escena
  var term = document.getElementById("terminal");
  if (term) {
    var escenas = JSON.parse(term.getAttribute("data-escenas"));
    if (soVisitante === "windows") {
      escenas.forEach(function (e) { e.forEach(function (p) { if (p[0] === "$" && p[1] === cmdSh) p[1] = cmdPs; }); });
    }
    var turno = 0;
    var linea = function (clase, texto) {
      var d = document.createElement("div");
      if (clase) { var s = document.createElement("span"); s.className = clase; s.textContent = texto; d.appendChild(s); }
      else d.textContent = texto || " ";
      term.appendChild(d); return d;
    };
    var cursor = function () {
      var d = document.createElement("div");
      d.innerHTML = '<span class="tp">' + promptTerm + '</span><span class="cursor"></span>';
      term.appendChild(d);
    };
    var reproducir = function (n) {
      var mio = ++turno;
      var pasos = escenas[n] || [];
      term.textContent = "";
      if (sinMovimiento) {
        pasos.forEach(function (p) { if (p[0] === "$") { var d = linea("tp", promptTerm); d.appendChild(document.createTextNode(p[1])); } else linea(p[0], p[1]); });
        cursor(); return;
      }
      var i = 0;
      var luego = function (f, ms) { setTimeout(function () { if (mio === turno) f(); }, ms); };
      var siguiente = function () {
        if (i >= pasos.length) { cursor(); return; }
        var p = pasos[i++];
        if (p[0] === "$") {
          var d = linea("tp", promptTerm); var t = document.createElement("span"); d.appendChild(t);
          var k = 0;
          var teclear = function () {
            if (k >= p[1].length) { luego(siguiente, 350); return; }
            t.textContent += p[1][k++];
            var demora = 30 * (0.6 + Math.random() * 0.8);
            luego(teclear, p[1][k - 1] === " " ? demora * 1.5 : demora);
          };
          teclear();
        } else {
          linea(p[0], p[1]); luego(siguiente, p[0] === "" ? 60 : 160);
        }
      };
      luego(siguiente, 250);
    };
    var botones = Array.prototype.slice.call(document.querySelectorAll("[data-escena]"));
    var elegir = function (b) {
      botones.forEach(function (o) { var si = o === b; o.classList.toggle("activo", si); o.setAttribute("aria-selected", si ? "true" : "false"); o.tabIndex = si ? 0 : -1; });
      reproducir(+b.getAttribute("data-escena"));
    };
    botones.forEach(function (b, k) {
      b.tabIndex = k === 0 ? 0 : -1;
      b.addEventListener("click", function () { elegir(b); });
      b.addEventListener("keydown", function (e) {
        var d = e.key === "ArrowDown" ? 1 : e.key === "ArrowUp" ? -1 : 0;
        if (!d) return;
        e.preventDefault();
        var o = botones[(k + d + botones.length) % botones.length]; o.focus(); elegir(o);
      });
    });
    setTimeout(function () { reproducir(0); }, 150);
  }

  // Copiar comandos
  document.addEventListener("click", function (e) {
    var boton = e.target.closest("[data-copiar]");
    if (!boton) return;
    var texto = boton.getAttribute("data-copiar");
    var original = boton.textContent;
    var listo = function () {
      boton.setAttribute("data-copiado", "");
      boton.textContent = document.documentElement.lang === "en" ? "Copied" : "Copiado";
      setTimeout(function () { boton.removeAttribute("data-copiado"); boton.textContent = original; }, 1600);
    };
    if (navigator.clipboard) navigator.clipboard.writeText(texto).then(listo, function () {});
  });

  // Barra de arriba: marca la página actual.
  var rutaActual = location.pathname.replace(/\.html$/, "").replace(/\/$/, "") || "/";
  document.querySelectorAll(".nav-enlaces a").forEach(function (a) {
    var h = a.getAttribute("href") || "";
    if (h.charAt(0) === "/" && (h.replace(/\/$/, "") || "/") === rutaActual) a.setAttribute("aria-current", "page");
  });

  // Pestañas accesibles
  document.querySelectorAll("[role=tablist]:not(.vitrina-lado)").forEach(function (lista) {
    var pestanas = Array.prototype.slice.call(lista.querySelectorAll("[role=tab]"));
    function activar(p) {
      pestanas.forEach(function (o) {
        var sel = o === p;
        o.setAttribute("aria-selected", sel ? "true" : "false");
        o.tabIndex = sel ? 0 : -1;
        document.getElementById(o.getAttribute("aria-controls")).hidden = !sel;
      });
    }
    pestanas.forEach(function (p, i) {
      p.addEventListener("click", function () { activar(p); });
      p.addEventListener("keydown", function (e) {
        var d = e.key === "ArrowRight" ? 1 : e.key === "ArrowLeft" ? -1 : 0;
        if (!d) return;
        var sig = pestanas[(i + d + pestanas.length) % pestanas.length];
        activar(sig); sig.focus();
      });
    });
    // Instalar: abrir la pestaña del sistema del visitante
    if (lista.hasAttribute("data-detectar-so")) {
      var p = soVisitante && lista.querySelector('[data-so="' + soVisitante + '"]');
      if (p) activar(p);
    }
  });

  // Tema claro / oscuro: alterna y recuerda la elección.
  document.addEventListener("click", function (e) {
    var b = e.target.closest(".tema-boton");
    if (!b) return;
    var raiz = document.documentElement;
    var actual = raiz.getAttribute("data-tema") ||
      (window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches ? "oscuro" : "claro");
    var nuevo = actual === "oscuro" ? "claro" : "oscuro";
    raiz.setAttribute("data-tema", nuevo);
    try { localStorage.setItem("cforge-tema", nuevo); } catch (err) {}
  });

  // Menú móvil
  var nav = document.querySelector(".nav");
  var menu = document.querySelector(".menu-boton");
  if (nav && menu) {
    menu.addEventListener("click", function () {
      var abierto = nav.toggleAttribute("data-abierto");
      menu.setAttribute("aria-expanded", abierto ? "true" : "false");
    });
    nav.addEventListener("click", function (e) {
      if (e.target.closest(".nav-enlaces a")) { nav.removeAttribute("data-abierto"); menu.setAttribute("aria-expanded", "false"); }
    });
  }

  // Índice de Aprende: resaltar la sección visible
  var enlaces = document.querySelectorAll(".docs-indice a");
  if (enlaces.length && "IntersectionObserver" in window) {
    var porId = {};
    enlaces.forEach(function (a) { porId[a.getAttribute("href").slice(1)] = a; });
    var obs = new IntersectionObserver(function (entradas) {
      entradas.forEach(function (en) {
        if (!en.isIntersecting) return;
        enlaces.forEach(function (a) { a.classList.remove("activo"); });
        var a = porId[en.target.id];
        if (a) a.classList.add("activo");
      });
    }, { rootMargin: "-20% 0px -70% 0px" });
    document.querySelectorAll(".docs-contenido section[id]").forEach(function (s) { obs.observe(s); });
  }

  // Forge mira el puntero (las pupilas se mueven dentro de los ojos).
  var forge = document.querySelector(".mascota-svg");
  if (forge && !sinMovimiento) {
    var pupilas = forge.querySelectorAll(".forge-pupila");
    var ultimo = null, programado = false;
    window.addEventListener("pointermove", function (e) {
      ultimo = e;
      if (programado) return;
      programado = true;
      requestAnimationFrame(function () {
        programado = false;
        var b = forge.getBoundingClientRect();
        var dx = ultimo.clientX - (b.left + b.width / 2), dy = ultimo.clientY - (b.top + b.height / 2);
        var d = Math.max(1, Math.sqrt(dx * dx + dy * dy)), k = Math.min(1, d / 260);
        var x = 14 + 14 * k * dx / d, y = 14 + 14 * k * dy / d;   // 0..28 unidades del SVG
        pupilas.forEach(function (p) { p.style.transform = "translate(" + x.toFixed(1) + "px," + y.toFixed(1) + "px)"; });
      });
    }, { passive: true });
  }

  // Instalar: marca la descarga de este equipo (sistema y arquitectura).
  // La arquitectura sale de userAgentData (Chrome, Edge) o, en un Mac sin
  // eso, de la GPU (Apple M… = Apple Silicon); si no se sabe, x64.
  var descargas = document.querySelectorAll('.tabla a[href*="/releases/download/"]');
  if (descargas.length && soVisitante) {
    var marcar = function (arm) {
      var nombre = soVisitante === "windows" ? "windows-" + (arm ? "arm64" : "x64") + ".zip"
        : soVisitante === "macos" ? "macos-" + (arm ? "arm64" : "x64") + ".tar.gz"
        : "linux-" + (arm ? "arm64" : "x64") + ".tar.gz";
      descargas.forEach(function (a) {
        if (a.getAttribute("href").slice(-nombre.length) !== nombre) return;
        var fila = a.closest("tr");
        if (!fila) return;
        fila.classList.add("fila-tuya");
        var marca = document.createElement("span");
        marca.className = "marca-tuya";
        marca.textContent = document.documentElement.lang === "en" ? "your computer" : "tu equipo";
        a.parentNode.appendChild(marca);
      });
    };
    var porUa = /aarch64|arm64|armv8/i.test(ua);
    if (navigator.userAgentData && navigator.userAgentData.getHighEntropyValues) {
      navigator.userAgentData.getHighEntropyValues(["architecture"]).then(function (v) { marcar(v.architecture === "arm" || porUa); }, function () { marcar(porUa); });
    } else if (soVisitante === "macos") {
      var gpu = "";
      try {
        var gl = document.createElement("canvas").getContext("webgl");
        var ext = gl && gl.getExtension("WEBGL_debug_renderer_info");
        if (ext) gpu = gl.getParameter(ext.UNMASKED_RENDERER_WEBGL) || "";
      } catch (e) { }
      marcar(/Apple M|Apple GPU/.test(gpu));
    } else {
      marcar(porUa);
    }
  }
})();
