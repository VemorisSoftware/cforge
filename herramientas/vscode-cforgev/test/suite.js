// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Corre dentro de VS Code: la extensión se activa, registra sus comandos y,
// si hay cforge (CFORGE), el servidor de lenguaje completa palabras clave y
// funciones de la biblioteca estándar.
"use strict";
const vscode = require("vscode");
const path = require("path");
const assert = require("assert");

const esperar = ms => new Promise(r => setTimeout(r, ms));

async function run() {
  const ext = vscode.extensions.getExtension("vemoris-group.cforgev-language");
  assert.ok(ext, "la extensión no está instalada");
  const carpeta = vscode.workspace.workspaceFolders[0].uri.fsPath;
  const doc = await vscode.workspace.openTextDocument(path.join(carpeta, "principal.cfv"));
  await vscode.window.showTextDocument(doc);
  assert.strictEqual(doc.languageId, "cforge", "los .cfv no se reconocen como C-Forge");
  await ext.activate();
  assert.ok(ext.isActive, "la extensión no se activó");
  console.log(`✓ extensión ${ext.packageJSON.version} activa`);

  const comandos = await vscode.commands.getCommands(true);
  const faltan = ext.packageJSON.contributes.commands.map(c => c.command).filter(c => !comandos.includes(c));
  assert.deepStrictEqual(faltan, [], "comandos sin registrar: " + faltan.join(", "));
  console.log(`✓ ${ext.packageJSON.contributes.commands.length} comandos registrados`);

  if (process.env.CFORGE) {
    // El servidor de lenguaje tarda en arrancar: hasta 60 s.
    const posicion = new vscode.Position(doc.lineCount - 1, 0);
    let etiquetas = [];
    for (let i = 0; i < 60; i++) {
      const lista = await vscode.commands.executeCommand("vscode.executeCompletionItemProvider", doc.uri, posicion);
      etiquetas = (lista && lista.items ? lista.items : []).map(it => typeof it.label === "string" ? it.label : it.label.label);
      // Los fragmentos (snippets) aparecen al instante; se espera a que
      // responda el servidor de lenguaje (funciones de la biblioteca).
      if (etiquetas.includes("crypto_cerrar") && etiquetas.includes("match")) break;
      await esperar(1000);
    }
    for (const esperado of ["coincidir", "match", "funcion", "texto", "crypto_cerrar"]) {
      assert.ok(etiquetas.includes(esperado), `el autocompletado no ofrece ${esperado}`);
    }
    console.log(`✓ autocompletado del servidor de lenguaje (${etiquetas.length} sugerencias)`);
  } else {
    console.log("· sin CFORGE: no se prueba el servidor de lenguaje");
  }
}

module.exports = { run };
