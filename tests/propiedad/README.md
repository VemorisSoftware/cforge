# Pruebas del revisor de préstamos (C-Forge 7.0)

(English below.)

Casos de [`docs/PROPIEDAD.md`](../../docs/PROPIEDAD.md). Corren con
`sh tests/propiedad/prueba.sh`; hasta que el compilador tenga `--propiedad`
(la vista previa), solo cuentan los casos.

- `compila/`: tienen que compilar; si traen `// salida:`, la salida tiene que
  ser esa, línea por línea.
- `falla/`: tienen que fallar con el código, en la línea y con el mensaje de
  la cabecera, en español (`// es:`) y en inglés (`// en:`, con
  `CFORGE_IDIOMA=en`). El mensaje es el principio del error; el «arreglo»
  y la flecha no se comparan.
- `pendientes/`: dependen de una decisión de §14 (`// decisión:`). Cuando
  esté tomada, cada uno pasa a `compila/` o a `falla/`.

Cabecera de cada caso (la línea del error cuenta desde la primera línea
después de `// ---`):

```cfv
// caso: Usar una lista después de moverla.
// espera: E0026            (o «compila»)
// línea: 3
// es: «a» ya no tiene su valor: se movió a «b» en la línea 2
// en: «a» no longer has its value: it was moved to «b» on line 2
// salida: …                (una por línea; solo en compila/)
// ---
```

## English

Borrow-checker cases for C-Forge 7.0. `compila/` must compile (and print
`// salida:` if given), `falla/` must fail with the code, line and message
in Spanish and English, and `pendientes/` wait for a decision in
`PROPIEDAD.md` §14. Run `sh tests/propiedad/prueba.sh`; until the compiler
has `--propiedad`, it only counts the cases.
