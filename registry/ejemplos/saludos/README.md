# saludos

Paquete de ejemplo del registro de C-Forge: una función con valor por
defecto, un error con mensaje y su prueba. Sirve de plantilla para el tuyo
(ver `docs/guias/publicar-paquete.md`).

```cfv
importar "saludos"
mostrar(saludo("Javier", 9))        // Buenos días, Javier
mostrar(saludo("Ana", 21, "en"))    // Good evening, Ana
```

Probar: `cforge test prueba.cfv`. Empaquetar: `cforge pkg build`.
