public class Saludo {
    public static String hola(String n) { return "Hola " + n + " desde Java"; }
    public static int suma(int a, int b) { return a + b; }
    public static long factorial(int n) { long r = 1; for (int i = 2; i <= n; i++) r *= i; return r; }
    public static double mitad(double x) { return x / 2; }
    public static String mitadTexto(double x) { return String.valueOf(x / 2); }
    public static void falla() { throw new IllegalStateException("roto"); }
    // Cada tipo primitivo de ida y de vuelta
    public static boolean noZ(boolean b) { return !b; }
    public static byte negB(byte b) { return (byte) -b; }
    public static char sigC(char c) { return (char) (c + 1); }
    public static short negS(short s) { return (short) -s; }
    public static int dobleI(int i) { return i * 2; }
    public static long dobleJ(long j) { return j * 2; }
    public static float mitadF(float f) { return f / 2; }
    public static double sumaD(double a, double b, float c, int d) { return a + b + c + d; }
    public double escala = 1.5;
    public double porEscala(double x) { return x * escala; }
    public float porEscalaF(float x) { return (float) (x * escala); }
}
