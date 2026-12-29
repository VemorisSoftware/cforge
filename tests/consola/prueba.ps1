# tests/consola/prueba.ps1 — Windows: los acentos en la consola.
#   pwsh tests/consola/prueba.ps1 ruta\a\diagnostico.exe
# Corre diagnostico.exe (tests/consola/diagnostico.cfv) dos veces:
#   1. dentro de una consola de verdad (ConPTY) puesta en la página 850;
#   2. con la salida redirigida a un archivo.
# En la consola, lo que sale por mostrar() tiene que verse bien con cualquier
# página de códigos; redirigido, tienen que salir los bytes UTF-8 tal cual.
# Además muestra la causa: los mismos bytes con WriteFile en la consola 850
# se ven mal. No cambia la página de códigos de la máquina: el chcp vale solo
# para la consola de la prueba.
param([Parameter(Mandatory = $true)][string]$Exe)
$ErrorActionPreference = "Stop"
$Exe = (Resolve-Path $Exe).Path

Add-Type -TypeDefinition @"
using System; using System.IO; using System.Runtime.InteropServices; using System.Text; using Microsoft.Win32.SafeHandles;
public static class ConPty {
  [StructLayout(LayoutKind.Sequential)] struct COORD { public short X; public short Y; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct STARTUPINFO { public int cb; public string lpReserved; public string lpDesktop; public string lpTitle; public int dwX, dwY, dwXSize, dwYSize, dwXCountChars, dwYCountChars, dwFillAttribute, dwFlags; public short wShowWindow, cbReserved2; public IntPtr lpReserved2, hStdInput, hStdOutput, hStdError; }
  [StructLayout(LayoutKind.Sequential)] struct STARTUPINFOEX { public STARTUPINFO StartupInfo; public IntPtr lpAttributeList; }
  [StructLayout(LayoutKind.Sequential)] struct PROCESS_INFORMATION { public IntPtr hProcess, hThread; public int dwProcessId, dwThreadId; }
  [DllImport("kernel32.dll", SetLastError = true)] static extern bool CreatePipe(out IntPtr r, out IntPtr w, IntPtr attr, int size);
  [DllImport("kernel32.dll", SetLastError = true)] static extern int CreatePseudoConsole(COORD size, IntPtr hIn, IntPtr hOut, uint flags, out IntPtr hpc);
  [DllImport("kernel32.dll")] static extern void ClosePseudoConsole(IntPtr hpc);
  [DllImport("kernel32.dll", SetLastError = true)] static extern bool InitializeProcThreadAttributeList(IntPtr list, int count, int flags, ref IntPtr size);
  [DllImport("kernel32.dll", SetLastError = true)] static extern bool UpdateProcThreadAttribute(IntPtr list, uint flags, IntPtr attr, IntPtr value, IntPtr cb, IntPtr prev, IntPtr ret);
  [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool CreateProcessW(string app, StringBuilder cmd, IntPtr pa, IntPtr ta, bool inherit, uint flags, IntPtr env, string dir, ref STARTUPINFOEX si, out PROCESS_INFORMATION pi);
  [DllImport("kernel32.dll")] static extern uint WaitForSingleObject(IntPtr h, uint ms);
  [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
  public static string Run(string cmd, int ms) {
    IntPtr inR, inW, outR, outW;
    if (!CreatePipe(out inR, out inW, IntPtr.Zero, 0) || !CreatePipe(out outR, out outW, IntPtr.Zero, 0)) throw new Exception("CreatePipe");
    IntPtr hpc; COORD c; c.X = 200; c.Y = 50;
    int hr = CreatePseudoConsole(c, inR, outW, 0, out hpc);
    if (hr != 0) throw new Exception("CreatePseudoConsole " + hr);
    IntPtr size = IntPtr.Zero;
    InitializeProcThreadAttributeList(IntPtr.Zero, 1, 0, ref size);
    STARTUPINFOEX si = new STARTUPINFOEX();
    si.StartupInfo.cb = Marshal.SizeOf(typeof(STARTUPINFOEX));
    // STARTF_USESTDHANDLES con las tres manos en cero: sin esto, cuando la
    // salida de quien llama está redirigida (en el CI lo está), el programa
    // hereda esa salida en vez de la consola nueva.
    si.StartupInfo.dwFlags = 0x100;
    si.lpAttributeList = Marshal.AllocHGlobal(size);
    if (!InitializeProcThreadAttributeList(si.lpAttributeList, 1, 0, ref size)) throw new Exception("InitializeProcThreadAttributeList");
    // PROC_THREAD_ATTRIBUTE_PSEUDOCONSOLE
    if (!UpdateProcThreadAttribute(si.lpAttributeList, 0, (IntPtr)0x00020016, hpc, (IntPtr)IntPtr.Size, IntPtr.Zero, IntPtr.Zero)) throw new Exception("UpdateProcThreadAttribute");
    PROCESS_INFORMATION pi;
    // EXTENDED_STARTUPINFO_PRESENT
    if (!CreateProcessW(null, new StringBuilder(cmd), IntPtr.Zero, IntPtr.Zero, false, 0x00080000, IntPtr.Zero, null, ref si, out pi)) throw new Exception("CreateProcess " + Marshal.GetLastWin32Error());
    CloseHandle(outW); CloseHandle(inR);
    var fs = new FileStream(new SafeFileHandle(outR, true), FileAccess.Read);
    var mem = new MemoryStream();
    var t = new System.Threading.Thread(() => { var b = new byte[4096]; try { int n; while ((n = fs.Read(b, 0, b.Length)) > 0) mem.Write(b, 0, n); } catch { } });
    t.IsBackground = true; t.Start();
    uint w = WaitForSingleObject(pi.hProcess, (uint)ms);
    System.Threading.Thread.Sleep(800);
    ClosePseudoConsole(hpc);
    t.Join(5000);
    CloseHandle(pi.hProcess); CloseHandle(pi.hThread); CloseHandle(inW);
    if (w != 0) throw new Exception("el programa no terminó a tiempo");
    return Encoding.UTF8.GetString(mem.ToArray());
  }
}
"@

# el texto esperado, por sus códigos (no depende de cómo se lea este archivo)
$acentos = -join ([char[]](0xE1, 0xE9, 0xED, 0xF3, 0xFA, 0x20, 0xF1, 0x20, 0xD1, 0x20, 0xFC, 0x20, 0xBF, 0x20, 0xA1, 0x20, 0x20AC))
$mal = 0
function Linea($texto, $inicio) {
    foreach ($l in ($texto -split "`n")) { if ($l.Trim().StartsWith($inicio)) { return $l.Trim() } }
    return ""
}

# 1. Una consola de verdad en la página 850
$bruto = [ConPty]::Run("cmd.exe /d /c `"chcp 850 >nul & `"$Exe`"`"", 30000)
$limpio = [regex]::Replace($bruto, "\x1b\][^\x07]*\x07", "")
$limpio = [regex]::Replace($limpio, "\x1b\[[0-9;?]*[ -/]*[@-~]", "")
$tipo = Linea $limpio "tipo="
$arreglado = Linea $limpio "arreglado:"
$crudo = Linea $limpio "crudo:"
Write-Host "consola 850 · $tipo"
Write-Host "consola 850 · $arreglado"
Write-Host "consola 850 · $crudo"
if ($tipo -notmatch "consola=si cp=850") { Write-Host "  X no es una consola en la pagina 850"; $mal = 1 }
if ($arreglado -ne "arreglado: $acentos") { Write-Host "  X mostrar() no escribe bien los acentos en la consola"; $mal = 1 }
if ($crudo -eq "crudo: $acentos") { Write-Host "  (los bytes con WriteFile tambien se ven bien: esta consola ya esta en UTF-8)" } else { Write-Host "  causa confirmada: los mismos bytes con WriteFile se ven mal en la pagina 850" }
if ((Linea $limpio "fin") -ne "fin") { Write-Host "  X el programa no llego al final"; $mal = 1 }

# 2. Redirigido a un archivo: los bytes UTF-8 tal cual
$archivo = Join-Path $env:TEMP "cforge-consola-salida.txt"
cmd.exe /d /c "`"$Exe`" > `"$archivo`""
$texto = [System.IO.File]::ReadAllText($archivo, [System.Text.Encoding]::UTF8)
$tipo2 = Linea $texto "tipo="
Write-Host "redirigido · $tipo2"
if ($tipo2 -notmatch "consola=no") { Write-Host "  X redirigido no deberia ser una consola"; $mal = 1 }
if ((Linea $texto "arreglado:") -ne "arreglado: $acentos") { Write-Host "  X redirigido: mostrar() no deja los bytes UTF-8"; $mal = 1 }
if ((Linea $texto "crudo:") -ne "crudo: $acentos") { Write-Host "  X redirigido: WriteFile no deja los bytes UTF-8"; $mal = 1 }

if ($mal -eq 0) { Write-Host "  OK consola de Windows: acentos bien en la pagina 850 y bytes UTF-8 al redirigir" }
exit $mal
