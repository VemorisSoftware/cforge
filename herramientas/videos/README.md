# Terminales de los videos

Las terminales de los videos de C-Forge se graban con la salida real del
compilador, no se animan a mano:

```sh
sh herramientas/videos/grabar.sh ./cforge
```

- `saludo.tape`: el guion para [VHS](https://github.com/charmbracelet/vhs)
  (crea `saludo.gif` y `saludo.mp4`).
- Sin VHS, `grabar.sh` usa asciinema (`saludo.cast`).

El flujo es `cforge nuevo saludo` → `cd saludo` →
`cforge build principal.cfv --release -o saludo` → `./saludo`.
