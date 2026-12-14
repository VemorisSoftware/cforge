/* herramientas/videos/interop/c/geometria.c — biblioteca de C de la demo:
 * structs por valor (de ida y de vuelta). */
#include <math.h>
typedef struct { double x, y; } Punto;
Punto punto_medio(Punto a, Punto b) { Punto m = { (a.x + b.x) / 2, (a.y + b.y) / 2 }; return m; }
double distancia(Punto a, Punto b) { return sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y)); }
/* struct con un struct adentro y un arreglo, también por valor (6.25) */
typedef struct { Punto a, b; double pesos[2]; } Segmento;
Punto punto_en(Segmento s) { Punto p = { s.a.x * s.pesos[0] + s.b.x * s.pesos[1], s.a.y * s.pesos[0] + s.b.y * s.pesos[1] }; return p; }
