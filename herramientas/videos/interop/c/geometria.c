/* herramientas/videos/interop/c/geometria.c — biblioteca de C de la demo:
 * structs por valor (de ida y de vuelta). */
#include <math.h>
typedef struct { double x, y; } Punto;
Punto punto_medio(Punto a, Punto b) { Punto m = { (a.x + b.x) / 2, (a.y + b.y) / 2 }; return m; }
double distancia(Punto a, Punto b) { return sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)); }
