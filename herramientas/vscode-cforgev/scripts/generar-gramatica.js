#!/usr/bin/env node
// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Genera syntaxes/cforgev.tmLanguage.json desde el compilador:
//   node scripts/generar-gramatica.js [ruta de cforge]      (por defecto: cforge)
//   node scripts/generar-gramatica.js --vocabulario vocab.json
// Las palabras clave, los tipos y las funciones salen de "cforge vocabulario";
// aquí solo está la forma de la gramática (qué color lleva cada cosa).
"use strict";
const fs = require("fs");
const path = require("path");
const childProcess = require("child_process");

function leerVocabulario(args) {
  const i = args.indexOf("--vocabulario");
  if (i >= 0) return JSON.parse(fs.readFileSync(args[i + 1], "utf8"));
  const cforge = args[0] || "cforge";
  const salida = childProcess.execFileSync(cforge, ["vocabulario"], { encoding: "utf8", maxBuffer: 64 * 1024 * 1024 });
  return JSON.parse(salida);
}

const escapar = p => p.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
// Más largas primero: así "funcion" no se corta en "fn".
const alternativa = palabras => [...new Set(palabras)].sort((a, b) => b.length - a.length || a.localeCompare(b)).map(escapar).join("|");
const palabra = palabras => `\\b(?:${alternativa(palabras)})\\b`;

function generar(v) {
  const cat = nombre => {
    const c = v.palabras[nombre];
    if (!c) throw new Error(`falta la categoría ${nombre} en cforge vocabulario`);
    return [...c.es, ...c.en];
  };
  const ingles = v.ingles || {};
  // Palabras (en ambos idiomas) que equivalen a una palabra española.
  const equivalentes = es => [es, ...Object.keys(ingles).filter(en => ingles[en] === es)];
  const decl = cat("declaracion");
  const funcionKw = equivalentes("funcion");
  const seaKw = equivalentes("sea");
  const tiposDecl = ["clase", "estructura", "interfaz", "enum", "enumeracion"].flatMap(equivalentes);
  const hereda = ["extiende", "implementa"].flatMap(equivalentes);
  const especial = cat("especial");
  const esto = equivalentes("esto");
  const sup = especial.filter(p => !esto.includes(p) && p !== "aguardar" && p !== "await");
  const asincrono = equivalentes("aguardar").concat(equivalentes("asincrona"));
  const modificadores = cat("modificador").filter(p => !hereda.includes(p) && !asincrono.includes(p));

  // Funciones de la biblioteca: por prefijo de módulo (acme_…) y, las que no
  // lo llevan, por nombre.
  const prefijos = [];
  const sueltas = new Set(v.runtime);
  for (const [modulo, funciones] of Object.entries(v.modulos)) {
    let usaPrefijo = false;
    for (const f of funciones) {
      if (f.startsWith(modulo + "_")) usaPrefijo = true; else sueltas.add(f);
    }
    if (usaPrefijo) prefijos.push(modulo);
  }
  for (const f of [...sueltas]) if (prefijos.some(p => f.startsWith(p + "_"))) sueltas.delete(f);
  const lineaLlamada = [];
  if (prefijos.length) lineaLlamada.push(`\\b(?:${alternativa(prefijos)})_[A-Za-z0-9_]+(?=\\s*\\()`);
  lineaLlamada.push(`\\b(?:${alternativa([...sueltas])})(?=\\s*\\()`);

  const ident = "[A-Za-z_\\u00C0-\\u024F][A-Za-z0-9_\\u00C0-\\u024F]*";
  return {
    $schema: "https://raw.githubusercontent.com/martinring/tmlanguage/master/tmlanguage.json",
    name: "C-Forge",
    scopeName: "source.cforgev",
    comment: "Generado por scripts/generar-gramatica.js desde cforge vocabulario. No editar a mano.",
    patterns: [{ include: "#codigo" }],
    repository: {
      codigo: { patterns: ["comentarios", "atributos", "textos", "numeros", "declaraciones", "palabras", "tipos", "constantes", "llamadas", "operadores", "bloques"].map(n => ({ include: "#" + n })) },
      bloques: { patterns: [["\\{", "\\}", "block"], ["\\(", "\\)", "parens"], ["\\[", "\\]", "brackets"]].map(([a, b, n]) => ({
        begin: a, end: b,
        beginCaptures: { 0: { name: `punctuation.section.${n}.begin.cforgev` } },
        endCaptures: { 0: { name: `punctuation.section.${n}.end.cforgev` } },
        patterns: [{ include: "#codigo" }]
      })) },
      comentarios: { patterns: [
        { name: "comment.line.documentation.cforgev", begin: "///", end: "$", beginCaptures: { 0: { name: "punctuation.definition.comment.cforgev" } }, patterns: [{ include: "#marcas" }] },
        { name: "comment.line.double-slash.cforgev", begin: "//", end: "$", beginCaptures: { 0: { name: "punctuation.definition.comment.cforgev" } }, patterns: [{ include: "#marcas" }] }
      ] },
      marcas: { patterns: [{ name: "keyword.other.todo.cforgev", match: "\\b(TODO|FIXME|NOTA|PENDIENTE|XXX)\\b" }] },
      atributos: {
        name: "meta.attribute.cforgev", begin: "#\\[", end: "\\]",
        beginCaptures: { 0: { name: "punctuation.definition.attribute.cforgev" } },
        endCaptures: { 0: { name: "punctuation.definition.attribute.cforgev" } },
        patterns: [{ name: "entity.other.attribute-name.cforgev", match: ident }, { include: "#textos" }, { include: "#numeros" }]
      },
      textos: {
        name: "string.quoted.double.cforgev", begin: "\"", end: "\"",
        beginCaptures: { 0: { name: "punctuation.definition.string.begin.cforgev" } },
        endCaptures: { 0: { name: "punctuation.definition.string.end.cforgev" } },
        patterns: [
          { name: "constant.character.escape.cforgev", match: "\\\\[nt\"\\\\{}]" },
          { name: "invalid.illegal.escape.cforgev", match: "\\\\." },
          { match: "\\{\\{" },
          {
            name: "meta.interpolation.cforgev",
            begin: "\\{(?=[A-Za-z_(][^:;\"{}]*\\})", end: "\\}",
            beginCaptures: { 0: { name: "punctuation.section.interpolation.begin.cforgev" } },
            endCaptures: { 0: { name: "punctuation.section.interpolation.end.cforgev" } },
            contentName: "meta.embedded.line.cforgev",
            patterns: [{ include: "#numeros" }, { include: "#palabras" }, { include: "#constantes" }, { include: "#llamadas" }, { include: "#operadores" }, { name: "variable.other.cforgev", match: ident }]
          }
        ]
      },
      numeros: { patterns: [
        { name: "constant.numeric.decimal.cforgev", match: "\\b\\d+\\.\\d+(?:[eE][+-]?\\d+)?\\b" },
        { name: "constant.numeric.decimal.cforgev", match: "\\b\\d+[eE][+-]?\\d+\\b" },
        { name: "constant.numeric.integer.cforgev", match: "\\b\\d+\\b" }
      ] },
      declaraciones: { patterns: [
        { match: `(?:\\b(extern)\\s+("[^"]*")\\s+)?\\b(${alternativa(funcionKw)})\\s+(${ident})`,
          captures: { 1: { name: "storage.type.extern.cforgev" }, 2: { name: "string.quoted.double.cforgev" }, 3: { name: "storage.type.function.cforgev" }, 4: { name: "entity.name.function.cforgev" } } },
        { match: `\\b(${alternativa(tiposDecl)})\\s+(${ident})`, captures: { 1: { name: "storage.type.class.cforgev" }, 2: { name: "entity.name.type.cforgev" } } },
        { match: `\\b(${alternativa(hereda)})\\s+(${ident})`, captures: { 1: { name: "storage.modifier.cforgev" }, 2: { name: "entity.other.inherited-class.cforgev" } } },
        { match: `\\b(${alternativa(seaKw)})\\s+(${ident})`, captures: { 1: { name: "storage.type.cforgev" }, 2: { name: "variable.other.declaration.cforgev" } } }
      ] },
      palabras: { patterns: [
        { match: `(?<=\\.)\\s*${ident}(?=\\s*\\()`, name: "entity.name.function.member.cforgev" },
        { match: `(?<=\\.)\\s*${ident}`, name: "variable.other.property.cforgev" },
        { name: "keyword.control.flow.cforgev", match: palabra(cat("salto")) },
        { name: "keyword.control.cforgev", match: palabra(cat("control")) },
        { name: "keyword.control.import.cforgev", match: palabra(cat("importacion")) },
        { name: "keyword.control.async.cforgev", match: palabra(asincrono) },
        { name: "storage.type.cforgev", match: palabra(decl) },
        { name: "storage.modifier.cforgev", match: palabra([...modificadores, ...hereda]) },
        { name: "variable.language.this.cforgev", match: palabra(esto) },
        ...(sup.length ? [{ name: "variable.language.super.cforgev", match: palabra(sup) }] : []),
        { name: "keyword.operator.logical.cforgev", match: palabra(cat("logico")) },
        { name: "support.function.builtin.cforgev", match: palabra(cat("basico")) }
      ] },
      tipos: { patterns: [
        { name: "support.type.primitive.cforgev", match: palabra(v.tipos.filter(t => !cat("constante").includes(t) && !decl.includes(t))) },
        { name: "keyword.operator.type.cforgev", match: "(\\?|\\*)(?=[A-Z][A-Za-z0-9_]*)" }
      ] },
      constantes: { patterns: [
        { name: "constant.language.cforgev", match: palabra(cat("constante")) },
        { name: "support.constant.variant.cforgev", match: palabra(cat("variante")) },
        { name: "constant.other.caps.cforgev", match: "\\b[A-Z][A-Z0-9_]{2,}\\b" },
        { name: "entity.name.type.cforgev", match: "\\b[A-Z][A-Za-z0-9_]*\\b" }
      ] },
      llamadas: { patterns: [
        ...lineaLlamada.map(m => ({ name: "support.function.builtin.cforgev", match: m })),
        { name: "entity.name.function.call.cforgev", match: `\\b${ident}(?=\\s*\\()` }
      ] },
      operadores: { patterns: [
        { name: "keyword.operator.arrow.cforgev", match: "=>" },
        { name: "keyword.operator.null-coalescing.cforgev", match: "\\?\\?" },
        { name: "keyword.operator.comparison.cforgev", match: "==|!=|<=|>=|<|>" },
        { name: "keyword.operator.assignment.cforgev", match: "=" },
        { name: "keyword.operator.arithmetic.cforgev", match: "\\+|-|\\*|/|%" },
        { name: "keyword.operator.propagation.cforgev", match: "\\?" },
        { name: "punctuation.separator.capture.cforgev", match: "\\|" },
        { name: "punctuation.separator.cforgev", match: "[,:;]" },
        { name: "punctuation.accessor.cforgev", match: "\\." }
      ] }
    }
  };
}

const args = process.argv.slice(2);
const v = leerVocabulario(args);
const destino = path.join(__dirname, "..", "syntaxes", "cforgev.tmLanguage.json");
fs.writeFileSync(destino, JSON.stringify(generar(v), null, 2) + "\n");
console.log(`✓ ${path.relative(process.cwd(), destino)} (cforge ${v.version}: ${Object.values(v.palabras).reduce((n, c) => n + c.es.length + c.en.length, 0)} palabras clave, ${v.tipos.length} tipos, ${v.runtime.length} funciones del runtime, ${Object.keys(v.modulos).length} módulos)`);
