"use strict";

// Extensión de C-Forge para VS Code: cliente del servidor de lenguaje
// "cforge lsp" (diagnósticos, autocompletado, ir a la definición,
// información al pasar el cursor y formateo) y comandos para ejecutar,
// comprobar y formatear archivos .cfv.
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

function runInTerminal(args) {
  const editor = vscode.window.activeTextEditor;
  if (!editor || editor.document.isUntitled) return;
  editor.document.save().then(() => {
    const terminal = vscode.window.createTerminal("C-Forge");
    terminal.show();
    terminal.sendText([cforgePath(), ...args, JSON.stringify(editor.document.uri.fsPath)].join(" "));
  });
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
  context.subscriptions.push(vscode.commands.registerCommand("cforge.debugFile", () => {
    const editor = vscode.window.activeTextEditor;
    if (!editor || editor.document.languageId !== "cforge") return;
    vscode.debug.startDebugging(vscode.workspace.getWorkspaceFolder(editor.document.uri),
      { type: "cforge", request: "launch", name: "C-Forge: depurar archivo", program: editor.document.uri.fsPath });
  }));
  startClient(context);
  context.subscriptions.push(vscode.commands.registerCommand("cforge.runFile", () => runInTerminal(["run"])));
  context.subscriptions.push(vscode.commands.registerCommand("cforge.checkFile", () => runInTerminal(["check"])));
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
