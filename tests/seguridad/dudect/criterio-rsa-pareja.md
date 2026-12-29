# RSA en ARM64, medición en pareja: criterio fijado antes de medir

Escrito y subido antes de lanzar la medición. No se cambia después de ver los
datos. Es la última medición para buscar la causa.

## Qué se mide

- Neoverse-N2, 8 máquinas pedidas, 4 vueltas por máquina, 700 muestras por
  clase, límite |t| = 4,5 (no se toca).
- **Originales, sin recompilar:** `F-o-b` (corrida 52095064834) y `P-o-b`
  (corrida 52166552922). Se comprueba su SHA-256 antes de medir; si no
  coincide, no se mide.
- **El mismo código con otros arneses:** `F-v-b` y `F-n-b`.
- **Candidato (`3a3826d`):** `K-v-a`, `K-v-b`, `K-v-c`, `K-n-a`, `K-n-b` y
  `K-n-c`: dos arneses por tres armados.
- **Control:** el mismo dato en las dos clases (`fi`) y OpenSSL.
- Modelos: `fa` (exponente 1 contra exponentes al azar), `f2` (dos exponentes
  fijos de tamaño completo) y `fi`.

Las corridas [RUIDO] no cuentan a favor ni en contra. «Válidas» son las [OK] y
las [FUGA].

## La medición vale si

1. Al menos 4 máquinas Neoverse-N2 terminan completas.
2. `F-o-b` tiene al menos 12 corridas válidas en `fa` y 12 en `fi`.
3. Los controles salen limpios: ninguna [FUGA] en `fi` y ninguna en OpenSSL.

Si no se cumple, el resultado es «sin conclusión». No se repite sin una
aprobación nueva.

## «El original falla»

`F-o-b` en `fa` cumple las dos cosas:

- al menos la mitad de sus corridas válidas son [FUGA];
- su mediana de |t| es mayor que la suya en `fi`, con p < 0,001 (permutación).

La referencia es la corrida 52166552922: 14 [FUGA], 0 limpias y 1 [RUIDO],
mediana 6,62. `P-o-b` se informa aparte: aquella vez dio 2 [FUGA] de 12 válidas, y
con tan pocas no decide.

## «El candidato no»

Los seis ejecutables del candidato en `fa` cumplen las tres cosas:

- ninguna [FUGA], en ninguno;
- ninguna mediana de |t| mayor que la suya en `fi` con p < 0,01/6 = 0,0017
  (seis comparaciones);
- la medición alcanza a ver una diferencia igual de grande. La menor diferencia
  relativa que se detecta (4,5 veces el error estándar, en partes por millón)
  no es mayor que la que mostró el original. El arnés original no escribe las
  medias: su diferencia se estima como su mediana de |t| por el error estándar
  de `F-n-b`, que ejecuta el mismo código con las mismas muestras.

## Qué se concluye

| Original | Candidato | `F-v-b` y `F-n-b` | Conclusión |
|---|---|---|---|
| falla | no | alguno con [FUGA] | El candidato quita la diferencia, en lo medido. |
| falla | no | los dos limpios | El original falla y el candidato no, pero el código de antes también sale limpio en otros ejecutables. No se puede atribuir al candidato. |
| falla | no, pero sin alcance suficiente | cualquiera | Candidato limpio, sin conclusión sobre el arreglo. |
| falla | [FUGA] o mediana distinta | cualquiera | El candidato no la quita. |
| ninguna [FUGA], o mediana igual a `fi` (p ≥ 0,001) | cualquiera | cualquiera | «No reproducida, no descartada». Se cierra. |
| algo intermedio | cualquiera | cualquiera | «Reproducida en parte». Se dan los números, sin atribuir nada al candidato. Se cierra. |

Aparte, pase lo que pase con `fa`: una [FUGA] en `f2`, en cualquier ejecutable, se
informa primero, porque son exponentes de tamaño completo.
