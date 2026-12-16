// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Abre VS Code con la extensión (carpeta del .vsix desempaquetado o el
// código fuente) y corre test/suite.js dentro de él.
//   node test/ejecutar.js [carpeta de la extensión]
"use strict";
const path = require("path");
const fs = require("fs");
const os = require("os");
const { runTests } = require("@vscode/test-electron");

async function main() {
  const extension = path.resolve(process.argv[2] || path.join(__dirname, ".."));
  const espacio = fs.mkdtempSync(path.join(os.tmpdir(), "cforge-prueba-"));
  fs.copyFileSync(path.join(__dirname, "ejemplo", "principal.cfv"), path.join(espacio, "principal.cfv"));
  if (process.env.CFORGE) {
    fs.mkdirSync(path.join(espacio, ".vscode"));
    fs.writeFileSync(path.join(espacio, ".vscode", "settings.json"), JSON.stringify({ "cforge.ruta": process.env.CFORGE }));
  }
  await runTests({
    extensionDevelopmentPath: extension,
    extensionTestsPath: path.join(__dirname, "suite.js"),
    launchArgs: [espacio, "--disable-extensions", "--skip-welcome", "--skip-release-notes"],
    extensionTestsEnv: { CFORGE: process.env.CFORGE || "" }
  });
}

main().catch(e => { console.error("✗ la extensión no pasó la prueba:", e && e.message ? e.message : e); process.exit(1); });
