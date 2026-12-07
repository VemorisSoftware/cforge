# Changelog — C-Forge Language Support (VS Code)

## 6.11.1

- La gramática de colores se genera desde el compilador (`cforge
  vocabulario`): palabras clave en español e inglés, tipos, funciones del
  runtime y de los 482 módulos de la biblioteca estándar.
- El autocompletado ofrece las palabras clave en inglés y los tipos.
- Publicación automática en el Marketplace con cada versión de C-Forge
  (las betas como versión preliminar).

## 6.10.1

- Resaltado reescrito para el lenguaje actual: palabras clave en español e
  inglés (`coincidir`/`match`, `async`/`await`, `comptime`, `estructura`,
  `enum`, `interfaz`, `inseguro`…), interpolación en textos, comentarios
  `///`, atributos `#[Exportar]`, `Ok`/`Error`/`Alguno`/`Ninguno`, tipos
  (`entero`, `i32`, `f64`…), nombres de funciones, clases y llamadas.
  Se quitaron palabras que el lenguaje no tiene (`cluster`, `gpu`, `jit`…).
- Comandos nuevos: *Compilar archivo*, *Compilar para…* (WebAssembly, Linux,
  Windows, macOS, Android, `--release`, `--lib`), *Ejecutar pruebas*,
  *Pruebas con cobertura*, *Documentación*, *Nuevo proyecto*, *Ejecutar
  proyecto*, *Instalar dependencias*, *REPL*, *Revisar la instalación*.
- Botones ▶ y depurar en la barra del editor, menú contextual y atajos
  (Ctrl+F5, Ctrl+Shift+B, Ctrl+Alt+T).
- Versión de `cforge` en la barra de estado, con aviso si no coincide con la
  extensión.
- Una sola terminal de C-Forge, rutas con espacios bien citadas (también en
  Windows) y el archivo se guarda antes de ejecutar.
- Fragmentos al día (sin `cforge.json` ni licencia MIT): `estructura`, `enum`,
  `coincidir`, hilos, `async`, `#[Exportar]`, `extern`, servidor web y `///`.
- Configuración del editor: comillas que no se cierran dentro de textos,
  regiones plegables (`// region`), sangría automática y `///` que continúa
  al pulsar Enter; formateador predeterminado para `.cfv`.
- Depuración en Linux, macOS y Windows (gdb o lldb).

## 3.7.0

- Versión sincronizada con C-Forge 3.7.0.
- Resaltado de sintaxis actualizado: `funcion`, `retornar`, `importar`, `exportar`,
  `clase`, `nuevo`, `intentar`, `capturar`, `lanzar`, `para`, `mientras`, `si`, `sino`,
  `sea`, `nulo`, `verdadero`, `falso`, `y`, `o`, `no`.
- Palabras clave de tipos anotadas: `numero`, `texto`, `booleano`, `lista`, `mapa`, `nulo`.
- Funciones de la stdlib resaltadas: `mostrar`, `longitud`, `agregar`, `eliminar`,
  `tipo`, `texto`, `numero`, `entero`, `raiz`, `abs`, `redondear` y más.
- Constantes SDL2 incluidas: `SDL_TIPO_TECLA_DOWN`, `SDL_TECLA_ESC`, etc.
- Soporte de snippets para patrones comunes (`funcion`, `clase`, `para`, `mientras`,
  `intentar/capturar`, `si/sino`).
- Icono de lenguaje actualizado para archivos `.cfv`.
- Eliminadas referencias a puentes Java, Python y JS que nunca existieron en esta versión.
- Eliminadas referencias a `console.log`, `System.out.println`, `gpu` y `cluster`.

## 2.6.0

- Primer lanzamiento público estable alineado con el motor nativo C-Forge 2.6.
- Resaltado básico de `.cfv`, configuración de bloques, pares de brackets.
- Comandos: `C-Forge: Ejecutar archivo`, `C-Forge: Comprobar archivo`.
- Icono oficial registrado en el Marketplace de VS Code.
