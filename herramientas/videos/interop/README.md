# Demo de interoperabilidad (video)

Un programa de C-Forge que usa, a la vez y con la salida real de la terminal:

- **C**: `extern estructura Punto` (struct por valor de ida y de vuelta) y
  `printf` (variádica).
- **C++**: la plantilla `Caja<T>`, instanciada para `double` y
  `std::string` (`cforge bindgen … --instancias`).
- **Rust**: `Pila<i64>` con el trait genérico `Contenedor<T>`.
- **Java** (JNI) y **C#** (.NET): `String` y `double`.
- **npm**: `lodash` desde C-Forge compilado a WebAssembly (Node.js).

En un Mac con Apple Silicon (con Xcode, Rust, un JDK, .NET y Node.js):

```sh
brew install vhs                                     # para grabar
sh herramientas/videos/interop/grabar.sh ./cforge    # → interop.gif e interop.mp4
```

Sin VHS usa asciinema (`interop.cast`). `--sin-grabar` solo la corre (así
la prueba el CI en macOS): `sh herramientas/videos/interop/grabar.sh --sin-grabar ./cforge`.

Archivos: `demo.cfv` (el programa), `preparar.sh` (compila las partes),
`ejecutar.sh` (la corre), `demo.tape` (guion de VHS) y `grabar.sh`.
