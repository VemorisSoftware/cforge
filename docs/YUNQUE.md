# Yunque: el ensamblador de C-Forge

Algunos tramos del recolector están escritos directamente en ensamblador,
porque ahí cada instrucción cuenta. Su fuente vive en
`bootstrap/nativo/ens/*.ens` y Yunque (`herramientas/yunque/yunque.cfv`, un
programa C-Forge) lo convierte en los bytes que lleva el compilador. No hace
falta `as`, `nasm` ni ninguna otra herramienta.

```
make ensamblado          # regenera los bytes dentro de bootstrap/nativo/gen_x64.cfv
make ensamblado-check    # prueba a Yunque y falla si los bytes no son los de su fuente
```

`make ensamblado-check` es parte de `make release-check`. Los bytes generados
quedan en el repositorio (una línea después de cada `// <yunque RUTA.ens>`),
igual que la semilla: así el compilador se puede construir sin haber corrido
Yunque antes. No se editan a mano.

## Bloques de código máquina escritos a mano

Es la lista completa (búsqueda en `bootstrap/nativo/`, `runtime/` y `stdlib/`
de tiras de bytes en texto y de instrucciones emitidas en bloque):

| Bloque | Fuente | Bytes | Plataforma |
|---|---|---|---|
| Marcado rápido del recolector (`__gc_marcar_rapido`) | `bootstrap/nativo/ens/gc_marcar.x64.ens` | 728 | x86-64 (Linux, macOS, Windows) |
| Barrido rápido del recolector (`__gc_barrer_rapido`) | `bootstrap/nativo/ens/gc_barrer.x64.ens` | 163 | x86-64 (Linux, macOS, Windows) |

ARM64, RISC-V y WebAssembly no tienen bloques así: usan las versiones en
C-Forge de `runtime/mem.cfv` (`gc_marcar_pila`, `gc_barrer_trozo`).

El resto del código máquina lo emite el compilador instrucción por
instrucción (`e1(…)`…`e8(…)`, `a64(…)`) desde `gen_x64.cfv`, `gen_a64.cfv`,
`gen_rv64.cfv`, `gen_wasm.cfv` y `cforge_self.cfv`: ese código sí es su propio
fuente. Las tiras de bytes de `runtime/medios.cfv` son firmas de formatos de
archivo (gzip, PNG, WAV), no código.

## Sintaxis

x86-64 en estilo Intel, una instrucción por línea:

```
.funcion x64_gc_barrer_bytes     ; la función del compilador que devuelve los bytes
palabra:                         ; una etiqueta
    mov rdx, [r9+r11*8]          ; memoria: [base], [base+disp], [base+indice*escala+disp]
    mov qword [r9+r11*8], 0      ; qword, dword o byte si el tamaño no sale de un registro
    and edi, 0x1f                ; inmediatos en decimal o 0x hexadecimal
    jne palabra                  ; los saltos eligen solos la forma corta o la larga
```

Instrucciones: `mov lea push pop add or adc sbb and sub xor cmp test inc dec
not neg shl shr sar bt bts btr bsf bsr nop ret jmp` y los saltos
condicionales (`je jne jb jae ja jbe js jns jl jge jle jg` y otros). Lo que
no sabe ensamblar es un error con archivo y línea; nunca inventa bytes.

## Pruebas

- `tests/yunque/instrucciones.ens`: 86 formas de instrucción contra
  `instrucciones.esperado`. Esos bytes se validaron una vez contra GNU `as`
  (iguales); la prueba no lo usa.
- `tests/yunque/error_*.ens`: fuentes que deben fallar.
- Los dos bloques del recolector: los bytes del compilador contra su fuente.
