# Terminal real de la demo de interoperabilidad (VHS). Lo corre grabar.sh,
# que deja cforge en el PATH y la demo preparada en $DEMO_DIR.
Output interop.gif
Output interop.mp4
Set Shell "bash"
Set FontSize 22
Set Width 1600
Set Height 720
Set Padding 32
Set TypingSpeed 45ms
Set Theme "Dracula"

Hide
Type "cd \"$DEMO_DIR\" && clear" Enter
Show

Type "# Un programa de C-Forge que usa C, C++, Rust, Java y C#" Sleep 600ms Enter
Type "cforge build demo.cfv -o demo && ./demo" Sleep 400ms Enter Sleep 6s
Type "# Y un paquete de npm desde WebAssembly" Sleep 600ms Enter
Type "cforge build npm/npm.cfv --target wasm -o npm/npm && node npm/npm.mjs" Sleep 400ms Enter Sleep 5s
