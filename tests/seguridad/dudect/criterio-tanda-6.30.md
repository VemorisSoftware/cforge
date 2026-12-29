# Tanda única de la 6.30: criterio propuesto, antes de medir

Propuesta sin aprobar. Se fija antes de lanzar y no se cambia después de ver
los datos.

- **Qué se mide:** la 6.30 ya integrada (`C`), la 6.29.1 (`V`) y OpenSSL, en las
  mismas máquinas. Tres armados, 20 000 muestras por clase (RSA, 700), modelos
  `f2` y `fi`; RSA, también `fa`. Límite |t| = 4,5.
- **Celda:** una función en un modelo de procesador. Vale con al menos 2 máquinas
  y 20 corridas válidas de cada armado; RSA, con al menos 12.
- **Celda limpia:** ninguna [FUGA] en los tres armados de `C`, y ninguna mediana
  de |t| en `f2` mayor que la suya en `fi` con p < 0,01 dividido por el número de
  celdas comparadas.
- **Celda que no pasa:** cualquier [FUGA] de `C`. No se descarta porque dependa del
  armado. Se informa con sus números.
- **Sin conclusión:** la que no junta las corridas, o la que tiene [FUGA] en `fi` o
  en OpenSSL.
- **`pendientes.txt`:** una línea sale solo si su celda queda limpia.
- **Procesadores:** GitHub no deja elegir el modelo. El que no toque se informa como
  «no medido», no como limpio.
