// Da vuelta k palabras de 64 bits, byte por byte y de orden, para ARM64: pasa
// un número de «el byte más alto primero» a palabras con la más baja primero,
// y al revés.
//
//   x0 → [destino][origen][k]        (no pueden ser el mismo lugar)
.text
sub sp,sp,#32
stp x2,x3,[sp]
str x4,[sp,#16]
ldp x2,x3,[x0]
ldr x1,[x0,#16]
add x2,x2,x1,lsl #3
1:
ldr x4,[x3],#8
rev x4,x4
str x4,[x2,#-8]!
sub x1,x1,#1
cbnz x1,1b
ldp x2,x3,[sp]
ldr x4,[sp,#16]
add sp,sp,#32
mov x1,xzr
mov x0,xzr
