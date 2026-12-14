#!/bin/sh
# tests/interop/prueba.sh COMPILADOR — Java (JNI), C# (.NET, hostfxr), C++
# (clang++), Rust (cargo), Go (cgo), Zig, Lua y WebAssembly dentro de un programa C-Forge. Cada parte se salta
# si falta su SDK.
set -e
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
T=$(mktemp -d)
cp -r "$RAIZ"/tests/interop/* "$T/"
cd "$T"
export CFORGE_STDLIB="$RAIZ/stdlib"
unset JAVA_TOOL_OPTIONS _JAVA_OPTIONS
# INTEROP_SOLO="dotnet cpp rust" corre solo esas partes, y entonces la falta
# de su SDK es un error (CI de macOS y Windows).
quiere() {
    [ -z "${INTEROP_SOLO:-}" ] && return 0
    case " $INTEROP_SOLO " in *" $1 "*) return 0 ;; esac
    return 1
}
hay() {
    command -v "$1" >/dev/null 2>&1 && return 0
    if [ -n "${INTEROP_SOLO:-}" ]; then echo "  ✗ falta $1 (INTEROP_SOLO lo exige)"; exit 1; fi
    return 1
}
if quiere java && hay javac; then
    javac Saludo.java
    "$C" java.cfv > java.txt 2>/dev/null
    cat > java.esperado <<'F'
Hola Javier desde Java
42
2432902008176640000
2.5
9
F
    head -5 java.txt | diff -u java.esperado -
    sed -n 7,8p java.txt | tr '\n' ' ' | grep -q '^2 \[uno, dos\] $'
    grep -q 'capturado: java: Saludo.falla: java.lang.IllegalStateException: roto' java.txt
    grep -q 'capturado: java: FindClass NoExiste: java.lang.NoClassDefFoundError: NoExiste' java.txt
    sed -n 11,15p java.txt > java.tipos
    cat > java.tipos.esperado <<'F'
[falso, -100, 66, 30000]
[-2000000000, 8000000000000, 2.5, 2.5]
4.25
1.4142135623730951
[6, 4.5]
F
    diff -u java.tipos.esperado java.tipos
    echo "  ✓ Java (JNI): estáticos, objetos, todos los primitivos (double y float incluidos), String y excepciones"
else
    echo "  - Java: sin JDK, se salta"
fi
if quiere dotnet && hay dotnet; then
    BASE=$(dirname "$(readlink -f "$(command -v dotnet)")")
    SDK=$(ls -d "$BASE"/sdk/*/ | sort -V | tail -1)
    RT=$(ls -d "$BASE"/shared/Microsoft.NETCore.App/*/ | sort -V | tail -1)
    mkdir -p bin
    dotnet "$SDK/Roslyn/bincore/csc.dll" -nologo -target:library -nostdlib -out:bin/Calc.dll \
        -r:"$RT/System.Runtime.dll" -r:"$RT/System.Runtime.InteropServices.dll" -r:"$RT/System.Private.CoreLib.dll" Calc.cs >/dev/null
    DOTNET_ROOT="$BASE" "$C" dotnet.cfv > dotnet.txt
    sed -n 1,2p dotnet.txt | tr '\n' ' ' | grep -q '^42 2432902008176640000 $'
    grep -q '^Hola Javier desde C# ' dotnet.txt
    grep -q 'capturado: dotnet: no se encontró Calc, Calc.NoExiste' dotnet.txt
    sed -n 5,7p dotnet.txt > dotnet.tipos
    cat > dotnet.tipos.esperado <<'F'
[2.5, 1.5, 6.875]
[250, -100, 30000, 66]
[-2000000000, 8000000000000, verdadero]
F
    diff -u dotnet.tipos.esperado dotnet.tipos
    echo "  ✓ C# (.NET): [UnmanagedCallersOnly], todos los primitivos (double y float incluidos) y textos UTF-8"
else
    echo "  - C#: sin .NET, se salta"
fi
export CFORGE_INTEROP="$T/interop"
if quiere cpp && hay clang++; then
    # El repositorio no guarda archivos .hpp/.cpp (100 % C-Forge): la
    # librería de ejemplo vive como .txt y se renombra aquí.
    mv cpp/geo.hpp.txt cpp/geo.hpp
    mv cpp/geo.cpp.txt cpp/geo.cpp
    "$C" bindgen cpp/geo.hpp --fuentes cpp/geo.cpp --instancias "Caja<double>;Caja<std::string>;maximo<int>;maximo<double>" > bg.txt 2>&1 || { cat bg.txt; exit 1; }
    grep -q '50 funciones; 1 omitidas → importar "cpp:geo"' bg.txt || { cat bg.txt; exit 1; }
    "$C" cpp.cfv > cpp.txt
    cat > cpp.esperado <<'F'
5
(4, 5)
8
[3, 12, [0, 3, 3], triángulo]
4
[3.141592653589793, 5, 5.5, 2432902008176640000, 2.5, verdadero]
[¡Hola, Javier!, 2.1666666666666665, [2, 3, 4, 5], [a, b, , c], x-y-z]
32.8084
error: geo: raíz de un negativo
error: geo: vértice fuera de rango
error: geo: lista vacía
[4.5, [4.5, 4.5, 4.5], hola, [hola, hola], 9, 2.5]
[{"a": 2, "b": 1}, 3.5, 1.5, nulo, valor 7, vacío]
[3, 10, {"1": uno, "2": dos}]
fin
F
    diff -u cpp.esperado cpp.txt
    "$C" build cpp.cfv --release -o cpp_rel >/dev/null
    ./cpp_rel | diff -u cpp.esperado -
    echo "  ✓ C++ (clang++): clases, sobrecargas, plantillas (instancias pedidas), std::string, std::vector, std::map, std::optional, std::unique_ptr, enums y excepciones"
else
    echo "  - C++: sin clang++, se salta"
fi
if quiere rust && hay cargo; then
    "$C" bindgen rust:rust/inventario --instancias "Pila<i64>;Pila<String>;maximo<f64>;maximo<i64>;identidad<String>" > bg.txt 2>&1 || { cat bg.txt; exit 1; }
    grep -q '49 funciones; 0 omitidas → importar "rust:inventario"' bg.txt || { cat bg.txt; exit 1; }
    "$C" rust.cfv > rust.txt
    cat > rust.esperado <<'F'
[45, café ($4.50 × 10), café, 10]
7
error: inventario: solo quedan 7
[4.05, 4.5]
[2, [café, té], [4.5, 3], 91.5]
20
0
[46, 2.333, nulo, [ÑU, AB], ñ, verdadero, aloh]
error: inventario: pánico: división por cero
4
[2, [3, 7], 7, 7, 1]
[[uno, dos], dos, uno]
[2.5, 4, eco]
[{"a": 3, "b": 1, "c": 1}, 3.5, 4, nulo, valor 5, vacío]
error: inventario: pila vacía
nulo
fin
F
    diff -u rust.esperado rust.txt
    "$C" build rust.cfv --release -o rust_rel >/dev/null
    ./rust_rel | diff -u rust.esperado -
    echo "  ✓ Rust (cargo): structs, métodos, campos, genéricos (instancias pedidas), trait genérico propio, Result, Option, Vec, HashMap, String y pánicos"
else
    echo "  - Rust: sin cargo, se salta"
fi
if quiere go && command -v go >/dev/null 2>&1; then
    mv go/calc/calc.go.txt go/calc/calc.go
    "$C" bindgen go:go/calc | grep -q '10 funciones; 1 omitidas → importar "go:calc"'
    "$C" go.cfv > go.txt
    cat > go.esperado <<'F'
42
2.5
HOLA!
[uno, dos, tres]
3.5
error: calc: división por cero
error: calc: pánico: boom
15
F
    diff -u go.esperado go.txt
    "$C" build go.cfv --release -o go_rel >/dev/null
    ./go_rel | diff -u go.esperado -
    "$C" bindgen go:strings | grep -q 'importar "go:strings"'
    printf 'importar "go:strings"\nmostrar(strings_Repeat("ab", 3))\n' > gostd.cfv
    test "$("$C" gostd.cfv)" = ababab
    echo "  ✓ Go (cgo): funciones, métodos, structs, slices, error, pánicos y la biblioteca estándar"
else
    echo "  - Go: sin go, se salta"
fi
if quiere zig && command -v zig >/dev/null 2>&1; then
    mv zig/vector.zig.txt zig/vector.zig
    "$C" bindgen zig:zig/vector.zig | grep -q '10 funciones; 1 omitidas → importar "zig:vector"'
    "$C" zig.cfv > zig.txt
    cat > zig.esperado <<'F'
42
2.5
verdadero
Hola Javier desde Zig
4
error: vector: Negativo
[2, 4, 6]
error: vector: entero fuera de rango
5
10
F
    diff -u zig.esperado zig.txt
    "$C" build zig.cfv --release -o zig_rel >/dev/null
    ./zig_rel | diff -u zig.esperado -
    echo "  ✓ Zig: funciones, structs con métodos, slices, errores y Allocator"
else
    echo "  - Zig: sin zig, se salta"
fi
LUA_OK=""
for l in liblua5.4.so.0 liblua5.4.so liblua.so.5.4 liblua.5.4.dylib liblua.dylib libluajit-5.1.so.2; do
    for d in /usr/lib/x86_64-linux-gnu /usr/lib/aarch64-linux-gnu /usr/lib /usr/lib64 /usr/local/lib /opt/homebrew/lib; do
        [ -e "$d/$l" ] && LUA_OK=1
    done
done
if quiere lua && [ -n "$LUA_OK" ]; then
    cat > lua.esperado <<'F'
42
2.5
HOLA
[forja, 3, verdadero, nulo]
{"a": 1, "b": [2, 3.5, x]}
500000500000
error: lua: cforge:1: roto
error: lua: cforge:1: unexpected symbol near '='
error: lua: noexiste no es una función
verdadero
Hola Javier desde Lua
error: lua: estado cerrado o inválido
F
    "$C" lua.cfv | diff -u lua.esperado -
    "$C" build lua.cfv --release -o lua_rel >/dev/null
    ./lua_rel | diff -u lua.esperado -
    echo "  ✓ Lua (API C): código, funciones, tablas ↔ listas y mapas, require y errores"
    for j in /usr/lib/x86_64-linux-gnu/libluajit-5.1.so.2 /usr/lib/aarch64-linux-gnu/libluajit-5.1.so.2; do
        if [ -e "$j" ]; then
            CFORGE_LUA="$j" "$C" lua.cfv | diff -u lua.esperado -
            echo "  ✓ LuaJIT"
        fi
    done
else
    echo "  - Lua: sin liblua, se salta"
fi
if quiere wasm; then
"$C" bindgen wasm:wasm/matematica.wasm | grep -q '6 funciones; 0 omitidas → importar "wasm:matematica"'
cat > wasm.esperado <<'F'
42
2432902008176640000
5
6765
HOLA FORJA
Hola desde C en WebAssembly (2 args)
  hola
  uno
FORJA=si
suma=500500
código: 3
F
"$C" wasm.cfv | diff -u wasm.esperado -
"$C" build wasm.cfv --release -o wasm_rel >/dev/null
./wasm_rel | diff -u wasm.esperado -
echo "  ✓ WebAssembly: bindgen wasm: (Zig) y programas WASI (C), sin runtime externo"
fi
if quiere hilos && command -v cc >/dev/null 2>&1 && [ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ]; then
    cd biblioteca
    "$C" build mate.cfv --lib -o libmate.so | grep -q 'libmate.so'
    grep -q 'const char \* mate_error(void);' mate.h
    mv prueba.c.txt prueba.c
    cc prueba.c -L. -lmate -Wl,-rpath,. -o prueba
    cat > c.esperado <<'F'
42
5
Hola Javier desde C-Forge (1)
Hola C desde C-Forge (2)
1 0
75025
4
0 [división por cero]
3 []
5688905
F
    ./prueba | diff -u c.esperado -
    CFORGE_GC_ESTRES=1 ./prueba | diff -u c.esperado -
    if command -v python3 >/dev/null 2>&1; then
        printf '42 5.0 Hola Python desde C-Forge (1) True 6765\n0 división por cero\n' > py.esperado
        python3 prueba.py | diff -u py.esperado -
        python3 comprobar.py libmate.so | grep -q '^OK$'
        # Reubicable (PIE, 6.14): empieza en 0, trae R_X86_64_RELATIVE y
        # cada proceso la carga en otra dirección (ASLR).
        readelf -lW libmate.so | awk '$1 == "LOAD" {print $3; exit}' | grep -q '^0x0*$'
        readelf -rW --use-dynamic libmate.so | grep -q R_X86_64_RELATIVE
        ! readelf -dW libmate.so | grep -q TEXTREL
        a1=$(python3 aslr.py ./libmate.so); a2=$(python3 aslr.py ./libmate.so)
        if [ "$(cat /proc/sys/kernel/randomize_va_space 2>/dev/null)" != 0 ]; then [ "$a1" != "$a2" ]; fi
        echo "  ✓ .so reubicable: sumar() en $a1 y en $a2 (dos procesos)"
        # Código relativo a rip (el de la .dll) en una .so cargada por
        # encima de 4 GiB: ninguna dirección absoluta de 32 bits.
        mkdir -p pic
        CFORGE_PIC=1 CFORGE_BASE_SO=7348420608 "$C" build mate.cfv --lib -o pic/libmate.so >/dev/null
        python3 comprobar.py pic/libmate.so | grep -q '^OK$'
        CFORGE_GC_ESTRES=1 python3 comprobar.py pic/libmate.so | grep -q '^OK$'
    fi
    cd ..
    echo "  ✓ C-Forge como biblioteca .so: C, Python (ctypes), errores y recolector"
    h=$(sh hilos/prueba.sh "$C" so)
    echo "$h" | sed 's/^/    /'
    echo "  ✓ .so con un contexto por hilo del sistema: 16 hilos × 100 000, recolector en estrés y TSan"
else
    echo "  - biblioteca .so: solo Linux x86-64 con cc, se salta"
fi
cd /; rm -rf "$T"
