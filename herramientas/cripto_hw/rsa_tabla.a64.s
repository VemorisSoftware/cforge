// Una entrada de la tabla de potencias, para ARM64, sin que se vea cuál.
//
//   x0 → [r][tabla: 16 entradas de k palabras seguidas][k][exponente, con el
//         byte más bajo primero][número de la cifra de 4 bits]
//
// Lee la cifra del exponente y recorre las 16 entradas enteras para cada
// palabra; la elegida se queda con una máscara. La cifra y las máscaras no
// salen de los registros. Al terminar los borra.
.text
sub sp,sp,#112
stp x2,x3,[sp]
stp x4,x5,[sp,#16]
stp x6,x7,[sp,#32]
stp x8,x9,[sp,#48]
stp x10,x11,[sp,#64]
stp x12,x13,[sp,#80]
ldp x2,x3,[x0]
ldp x4,x5,[x0,#16]
ldr x6,[x0,#32]
lsr x7,x6,#1
and x6,x6,#1
ldrb w5,[x5,x7]
lsr x7,x5,#4
neg x6,x6
eor x7,x7,x5
and x7,x7,x6
eor x5,x5,x7
and x5,x5,#15
lsl x13,x4,#3
mov x1,x4
1:
mov x8,x3
mov x9,xzr
mov x10,xzr
2:
ldr x11,[x8]
add x8,x8,x13
eor x12,x9,x5
sub x12,x12,#1
and x11,x11,x12,asr #63
orr x10,x10,x11
add x9,x9,#1
cmp x9,#16
b.ne 2b
str x10,[x2],#8
add x3,x3,#8
sub x1,x1,#1
cbnz x1,1b
ldp x2,x3,[sp]
ldp x4,x5,[sp,#16]
ldp x6,x7,[sp,#32]
ldp x8,x9,[sp,#48]
ldp x10,x11,[sp,#64]
ldp x12,x13,[sp,#80]
add sp,sp,#112
mov x1,xzr
mov x0,xzr
