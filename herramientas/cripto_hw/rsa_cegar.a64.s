// Exponente cegado para ARM64: r = d + z·(e·d - 1) = d·(1 + z·e) - z.
//
//   x0 → [r: k + 2 palabras][d: k palabras][k][e, de una palabra][z, al azar]
//
// Como e·d - 1 es múltiplo del orden, elevar a r da lo mismo que elevar a d,
// y r es distinto cada vez. El largo de r no depende de d ni de z. Los
// productos y los acarreos van en registros; los saltos cuentan palabras.
.text
sub sp,sp,#144
stp x2,x3,[sp]
stp x4,x5,[sp,#16]
stp x6,x7,[sp,#32]
stp x8,x9,[sp,#48]
stp x10,x11,[sp,#64]
stp x12,x13,[sp,#80]
stp x14,x15,[sp,#96]
ldp x2,x3,[x0]
ldp x4,x5,[x0,#16]
ldr x6,[x0,#32]
// x8:x7 = 1 + z·e
mul x7,x6,x5
umulh x8,x6,x5
adds x7,x7,#1
cinc x8,x8,cs
// x11:x10:x9 = lo acumulado; x12 = la palabra anterior de d; x1 = lo que
// falta restar
mov x9,xzr
mov x10,xzr
mov x11,xzr
mov x12,xzr
mov x1,x6
add x4,x4,#2
1:
// las dos últimas vueltas toman un cero en vez de d
mov x13,xzr
cmp x4,#2
b.ls 2f
ldr x13,[x3],#8
2:
mul x14,x13,x7
umulh x15,x13,x7
adds x9,x9,x14
adcs x10,x10,x15
adc x11,x11,xzr
mul x14,x12,x8
umulh x15,x12,x8
adds x9,x9,x14
adcs x10,x10,x15
adc x11,x11,xzr
subs x14,x9,x1
cset x1,cc
str x14,[x2],#8
mov x9,x10
mov x10,x11
mov x11,xzr
mov x12,x13
sub x4,x4,#1
cbnz x4,1b
ldp x2,x3,[sp]
ldp x4,x5,[sp,#16]
ldp x6,x7,[sp,#32]
ldp x8,x9,[sp,#48]
ldp x10,x11,[sp,#64]
ldp x12,x13,[sp,#80]
ldp x14,x15,[sp,#96]
add sp,sp,#144
subs xzr,xzr,xzr
mov x1,xzr
mov x0,xzr
