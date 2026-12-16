// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"use strict";

// Extensión de C-Forge para VS Code: cliente del servidor de lenguaje
// "cforge lsp" (diagnósticos, autocompletado, ir a la definición,
// información al pasar el cursor y formateo), depuración, comandos para
// ejecutar, comprobar, compilar (para cada plataforma), probar y documentar,
// proyectos (cforge.toml) y la versión de cforge en la barra de estado.
const vscode = require("vscode");
const childProcess = require("child_process");
const fs = require("fs");
const os = require("os");
const path = require("path");
const { LanguageClient, TransportKind } = require("vscode-languageclient/node");

let client;

function cforgePath() {
  return vscode.workspace.getConfiguration("cforge").get("ruta") || "cforge";
}

function startClient(context) {
  if (!vscode.workspace.getConfiguration("cforge").get("lsp.habilitado", true)) return;
  const serverOptions = {
    command: cforgePath(),
    args: ["lsp"],
    transport: TransportKind.stdio
  };
  const clientOptions = {
    documentSelector: [{ scheme: "file", language: "cforge" }, { scheme: "untitled", language: "cforge" }],
    outputChannelName: "C-Forge"
  };
  client = new LanguageClient("cforge", "C-Forge", serverOptions, clientOptions);
  client.start().catch(error => {
    vscode.window.showWarningMessage(
      `C-Forge: no se pudo iniciar "${cforgePath()} lsp" (${error.message}). ` +
      "Instala C-Forge desde https://c-forge.org o ajusta el ajuste cforge.ruta."
    );
  });
  context.subscriptions.push({ dispose: () => client && client.stop() });
}

// Comillas para la terminal integrada (PowerShell en Windows, sh en el resto).
function citar(texto) {
  if (process.platform === "win32") return `"${texto.replace(/"/g, '`"')}"`;
  return `'${texto.replace(/'/g, "'\\''")}'`;
}

function comandoCforge() {
  const ruta = cforgePath();
  if (!/[\s'"]/.test(ruta)) return ruta;
  return process.platform === "win32" ? `& ${citar(ruta)}` : citar(ruta);
}

let terminal;
function enTerminal(texto, cwd) {
  if (!terminal || terminal.exitStatus !== undefined) {
    terminal = vscode.window.createTerminal({ name: "C-Forge", cwd });
  }
  terminal.show(true);
  terminal.sendText(texto);
}

// Ejecuta "cforge <args> <archivo actual> <extra>" en la terminal de C-Forge.
// uri: el archivo elegido en el explorador o en la barra del editor (si no, el activo).
async function runInTerminal(args, extra = [], uri) {
  let documento;
  if (uri instanceof vscode.Uri) {
    documento = await vscode.workspace.openTextDocument(uri);
  } else {
    const editor = vscode.window.activeTextEditor;
    documento = editor && editor.document;
  }
  if (!documento || documento.languageId !== "cforge") {
    vscode.window.showInformationMessage("C-Forge: abre un archivo .cfv.");
    return;
  }
  if (documento.isUntitled) {
    vscode.window.showInformationMessage("C-Forge: guarda el archivo primero.");
    return;
  }
  if (documento.isDirty) await documento.save();
  const archivo = documento.uri.fsPath;
  enTerminal([comandoCforge(), ...args, citar(archivo), ...extra].join(" "), path.dirname(archivo));
}

// Comando de proyecto (sin archivo): en la carpeta del espacio de trabajo.
function enProyecto(args) {
  const carpeta = vscode.workspace.workspaceFolders && vscode.workspace.workspaceFolders[0];
  enTerminal([comandoCforge(), ...args].join(" "), carpeta ? carpeta.uri.fsPath : undefined);
}

async function compilarComo() {
  const destinos = [
    { label: "Este sistema", args: [] },
    { label: "Optimizado (--release)", args: ["--release"] },
    { label: "WebAssembly", args: ["--target", "wasm"] },
    { label: "Linux x86-64", args: ["--target", "linux"] },
    { label: "Linux ARM64", args: ["--target", "linux-arm64"] },
    { label: "Windows x86-64", args: ["--target", "windows"] },
    { label: "Windows ARM64", args: ["--target", "windows-arm64"] },
    { label: "macOS Apple Silicon", args: ["--target", "macos-arm64"] },
    { label: "macOS Intel", args: ["--target", "macos"] },
    { label: "Android ARM64", args: ["--target", "android-arm64"] },
    { label: "Biblioteca (--lib)", args: ["--lib"] }
  ];
  const elegido = await vscode.window.showQuickPick(destinos, { placeHolder: "C-Forge: ¿para dónde compilar?" });
  if (elegido) runInTerminal(["build"], elegido.args);
}

async function nuevoProyecto() {
  const nombre = await vscode.window.showInputBox({ prompt: "Nombre del proyecto", value: "mi-proyecto", validateInput: v => /^[A-Za-z0-9_-]+$/.test(v) ? null : "Solo letras, números, - y _" });
  if (!nombre) return;
  const destino = await vscode.window.showOpenDialog({ canSelectFolders: true, canSelectFiles: false, openLabel: "Crear aquí" });
  if (!destino || !destino[0]) return;
  const padre = destino[0].fsPath;
  childProcess.execFile(cforgePath(), ["init", nombre], { cwd: padre }, (error, _out, stderr) => {
    if (error) {
      vscode.window.showErrorMessage(`C-Forge: ${(stderr || error.message).trim()}`);
      return;
    }
    vscode.commands.executeCommand("vscode.openFolder", vscode.Uri.file(path.join(padre, nombre)), { forceNewWindow: false });
  });
}

// Barra de estado: versión de cforge (y aviso si no coincide con la extensión).
function mostrarVersion(context) {
  const item = vscode.window.createStatusBarItem(vscode.StatusBarAlignment.Right, 100);
  item.command = "cforge.version";
  context.subscriptions.push(item);
  const actualizar = () => {
    childProcess.execFile(cforgePath(), ["--version"], { timeout: 10000 }, (error, out) => {
      const m = !error && /C-Forge (\d+\.\d+\.\d+)/.exec(out || "");
      if (!m) {
        item.text = "$(warning) C-Forge";
        item.tooltip = "No se encontró cforge. Instálalo desde https://c-forge.org o revisa el ajuste cforge.ruta.";
      } else {
        const propia = context.extension ? context.extension.packageJSON.version : "";
        item.text = `$(flame) C-Forge ${m[1]}`;
        item.tooltip = propia && propia !== m[1]
          ? `cforge ${m[1]} · extensión ${propia}: actualiza uno de los dos para que coincidan.`
          : `cforge ${m[1]}`;
      }
      const editor = vscode.window.activeTextEditor;
      if (editor && editor.document.languageId === "cforge") item.show(); else item.hide();
    });
  };
  actualizar();
  context.subscriptions.push(vscode.window.onDidChangeActiveTextEditor(actualizar));
  context.subscriptions.push(vscode.workspace.onDidChangeConfiguration(e => { if (e.affectsConfiguration("cforge.ruta")) actualizar(); }));
}

// Depurar: "cforge build -g" y gdb a través de la extensión C/C++ (cppdbg).
// Los valores de C-Forge se ven legibles gracias al script de gdb que va
// dentro del ejecutable.
function compilarConDepuracion(programa) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), "cforge-depurar-"));
  const salida = path.join(dir, path.basename(programa, ".cfv") + (process.platform === "win32" ? ".exe" : ""));
  return new Promise((resolve, reject) => {
    childProcess.execFile(cforgePath(), ["build", "-g", programa, "-o", salida], { cwd: path.dirname(programa) }, (error, _out, stderr) => {
      if (error) reject(new Error((stderr || error.message).trim()));
      else resolve({ dir, salida });
    });
  });
}

class ProveedorDepuracion {
  provideDebugConfigurations() {
    return [{ type: "cforge", request: "launch", name: "C-Forge: depurar archivo", program: "${file}" }];
  }

  async resolveDebugConfiguration(_carpeta, config) {
    if (!config.type && !config.request) {
      const editor = vscode.window.activeTextEditor;
      if (!editor || editor.document.languageId !== "cforge") return undefined;
      config = { type: "cforge", request: "launch", name: "C-Forge: depurar archivo", program: editor.document.uri.fsPath };
    }
    const conLldb = process.platform !== "linux";
    const necesaria = conLldb ? "vadimcn.vscode-lldb" : "ms-vscode.cpptools";
    if (!vscode.extensions.getExtension(necesaria)) {
      const instalar = conLldb ? "Instalar CodeLLDB" : "Instalar C/C++";
      const texto = conLldb
        ? "C-Forge: para depurar en macOS y Windows hace falta la extensión CodeLLDB (usa lldb)."
        : "C-Forge: para depurar hace falta la extensión C/C++ de Microsoft (usa gdb).";
      const r = await vscode.window.showErrorMessage(texto, instalar);
      if (r === instalar) vscode.commands.executeCommand("workbench.extensions.installExtension", necesaria);
      return undefined;
    }
    const programa = config.program || (vscode.window.activeTextEditor && vscode.window.activeTextEditor.document.uri.fsPath);
    if (!programa) return undefined;
    const documento = vscode.workspace.textDocuments.find(d => d.uri.fsPath === programa);
    if (documento && documento.isDirty) await documento.save();
    let compilado;
    try {
      compilado = await compilarConDepuracion(programa);
    } catch (error) {
      vscode.window.showErrorMessage(`C-Forge: ${error.message}`);
      return undefined;
    }
    if (conLldb) {
      return {
        type: "lldb",
        request: "launch",
        name: config.name || "C-Forge",
        program: compilado.salida,
        args: config.args || [],
        cwd: config.cwd || path.dirname(programa),
        initCommands: [`command script import "${path.join(__dirname, "cforge_lldb.py")}"`]
      };
    }
    return {
      type: "cppdbg",
      request: "launch",
      name: config.name || "C-Forge",
      program: compilado.salida,
      args: config.args || [],
      cwd: config.cwd || path.dirname(programa),
      MIMode: "gdb",
      miDebuggerPath: config.depurador || "gdb",
      stopAtEntry: false,
      setupCommands: [
        { text: "-enable-pretty-printing", ignoreFailures: true },
        { text: `add-auto-load-safe-path ${compilado.dir}`, ignoreFailures: true }
      ]
    };
  }
}

function activate(context) {
  context.subscriptions.push(vscode.debug.registerDebugConfigurationProvider("cforge", new ProveedorDepuracion()));
  context.subscriptions.push(vscode.commands.registerCommand("cforge.debugFile", uri => {
    const editor = vscode.window.activeTextEditor;
    const destino = uri instanceof vscode.Uri ? uri : editor && editor.document.languageId === "cforge" ? editor.document.uri : undefined;
    if (!destino) return;
    vscode.debug.startDebugging(vscode.workspace.getWorkspaceFolder(destino),
      { type: "cforge", request: "launch", name: "C-Forge: depurar archivo", program: destino.fsPath });
  }));
  startClient(context);
  mostrarVersion(context);
  const registrar = (nombre, f) => context.subscriptions.push(vscode.commands.registerCommand(nombre, f));
  registrar("cforge.runFile", uri => runInTerminal(["run"], [], uri));
  registrar("cforge.checkFile", uri => runInTerminal(["check"], [], uri));
  registrar("cforge.buildFile", uri => runInTerminal(["build"], [], uri));
  registrar("cforge.buildFileAs", compilarComo);
  registrar("cforge.testFile", uri => runInTerminal(["test"], [], uri));
  registrar("cforge.testFileCoverage", uri => runInTerminal(["test"], ["--coverage"], uri));
  registrar("cforge.docFile", uri => runInTerminal(["doc"], [], uri));
  registrar("cforge.runProject", () => enProyecto(["run"]));
  registrar("cforge.newProject", nuevoProyecto);
  registrar("cforge.installDeps", () => enProyecto(["install"]));
  registrar("cforge.repl", () => enProyecto(["repl"]));
  registrar("cforge.doctor", () => enProyecto(["doctor"]));
  registrar("cforge.version", () => enProyecto(["--version"]));
  context.subscriptions.push(vscode.commands.registerCommand("cforge.formatFile", () =>
    vscode.commands.executeCommand("editor.action.formatDocument")));
  context.subscriptions.push(vscode.commands.registerCommand("cforge.restartServer", async () => {
    if (client) await client.stop();
    startClient(context);
  }));
}

function deactivate() {
  return client ? client.stop() : undefined;
}

module.exports = { activate, deactivate };
