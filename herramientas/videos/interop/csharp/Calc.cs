// herramientas/videos/interop/csharp/Calc.cs
using System;
using System.Runtime.InteropServices;
public static class Calc {
    [UnmanagedCallersOnly] public static double Area(double r) => Math.PI * r * r;
    [UnmanagedCallersOnly] public static IntPtr Version() => Marshal.StringToCoTaskMemUTF8(".NET " + Environment.Version);
}
