# Terminal real de C-Forge para los videos (VHS: https://github.com/charmbracelet/vhs).
# Lo corre grabar.sh, que deja cforge en el PATH y una carpeta vacía.
Output saludo.gif
Output saludo.mp4
Set Shell "bash"
Set FontSize 28
Set Width 1280
Set Height 640
Set Padding 36
Set TypingSpeed 60ms
Set Theme "Dracula"

Hide
Type "cd \"$GRABAR_DIR\" && clear" Enter
Show

Type "cforge nuevo saludo" Sleep 400ms Enter Sleep 1.2s
Type "cd saludo" Sleep 300ms Enter Sleep 600ms
Type "cforge build principal.cfv --release -o saludo" Sleep 400ms Enter Sleep 2.5s
Type "./saludo" Sleep 300ms Enter Sleep 2.5s
