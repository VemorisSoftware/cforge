using System;
using System.Runtime.InteropServices;
public static class Calc {
    [UnmanagedCallersOnly] public static int Sumar(int a, int b) => a + b;
    [UnmanagedCallersOnly] public static long Factorial(int n) { long r = 1; for (int i = 2; i <= n; i++) r *= i; return r; }
    [UnmanagedCallersOnly] public static IntPtr Saludo(IntPtr nombre) =>
        Marshal.StringToCoTaskMemUTF8("Hola " + Marshal.PtrToStringUTF8(nombre) + " desde C# " + Environment.Version);
    // Cada tipo primitivo de ida y de vuelta
    [UnmanagedCallersOnly] public static double Mitad(double x) => x / 2;
    [UnmanagedCallersOnly] public static float MitadF(float x) => x / 2;
    [UnmanagedCallersOnly] public static double Mezcla(int a, double b, long c, float d, byte e, double f) => a + b + c + d + e + f;
    [UnmanagedCallersOnly] public static byte NoB(byte b) => (byte)(255 - b);
    [UnmanagedCallersOnly] public static sbyte NegSB(sbyte b) => (sbyte)(-b);
    [UnmanagedCallersOnly] public static short NegS(short s) => (short)(-s);
    [UnmanagedCallersOnly] public static ushort SigC(ushort c) => (ushort)(c + 1);
    [UnmanagedCallersOnly] public static int DobleI(int i) => i * 2;
    [UnmanagedCallersOnly] public static long DobleJ(long j) => j * 2;
    [UnmanagedCallersOnly] public static byte NoZ(byte z) => (byte)(z == 0 ? 1 : 0);
}
