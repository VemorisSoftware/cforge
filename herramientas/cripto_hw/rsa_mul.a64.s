// Producto de Montgomery para ARM64, con palabras de 64 bits (mul y umulh).
//
//   x0 → [r][a][b][n][n0 = -1/n mod 2^64][k palabras][t: k palabras de trabajo]
//
// r = a·b·2^(-64k) mod n, con a y b menores que n; r puede ser a o b. Cada
// vuelta suma a[i]·b y m·n a la vez: los productos y los acarreos van en
// registros y a la memoria solo se escribe cada palabra ya sumada, siempre en
// el mismo lugar. La resta final se hace siempre, con una máscara. Los saltos
// cuentan palabras. Al terminar borra t, los registros y
// las banderas.
.text
sub sp,sp,#192
stp x2,x3,[sp]
stp x4,x5,[sp,#16]
stp x6,x7,[sp,#32]
stp x8,x9,[sp,#48]
stp x10,x11,[sp,#64]
stp x12,x13,[sp,#80]
stp x14,x15,[sp,#96]
stp x19,x20,[sp,#112]
stp x21,x22,[sp,#128]
stp x23,x24,[sp,#144]
ldp x24,x2,[x0]
ldp x3,x4,[x0,#16]
ldp x5,x1,[x0,#32]
ldr x6,[x0,#48]
mov x20,x1
mov x23,x6
1:
str xzr,[x23],#8
sub x20,x20,#1
cbnz x20,1b
mov x7,xzr
mov x19,x1
2:
ldr x8,[x2],#8
mov x21,x3
mov x22,x4
mov x23,x6
ldr x15,[x21],#8
ldr x14,[x23]
mul x12,x8,x15
umulh x10,x8,x15
adds x14,x14,x12
cinc x10,x10,cs
mul x9,x14,x5
ldr x15,[x22],#8
mul x12,x9,x15
umulh x11,x9,x15
adds x14,x14,x12
cinc x11,x11,cs
sub x20,x1,#1
cbz x20,4f
3:
ldr x15,[x21],#8
mul x12,x8,x15
umulh x13,x8,x15
adds x12,x12,x10
cinc x10,x13,cs
ldr x14,[x23,#8]
adds x14,x14,x12
cinc x10,x10,cs
ldr x15,[x22],#8
mul x12,x9,x15
umulh x13,x9,x15
adds x12,x12,x11
cinc x11,x13,cs
adds x14,x14,x12
cinc x11,x11,cs
str x14,[x23],#8
sub x20,x20,#1
cbnz x20,3b
4:
adds x14,x10,x11
cset x12,cs
adds x14,x14,x7
cinc x7,x12,cs
str x14,[x23]
sub x19,x19,#1
cbnz x19,2b
// ¿t ≥ n? (x7 es la palabra de arriba de t)
mov x20,x1
mov x22,x4
mov x23,x6
subs xzr,xzr,xzr
5:
ldr x14,[x23],#8
ldr x15,[x22],#8
sbcs x14,x14,x15
sub x20,x20,#1
cbnz x20,5b
sbcs x7,x7,xzr
csetm x9,cs
mov x20,x1
mov x22,x4
mov x23,x6
subs xzr,xzr,xzr
6:
ldr x14,[x23]
str xzr,[x23],#8
ldr x15,[x22],#8
and x15,x15,x9
sbcs x14,x14,x15
str x14,[x24],#8
sub x20,x20,#1
cbnz x20,6b
ldp x2,x3,[sp]
ldp x4,x5,[sp,#16]
ldp x6,x7,[sp,#32]
ldp x8,x9,[sp,#48]
ldp x10,x11,[sp,#64]
ldp x12,x13,[sp,#80]
ldp x14,x15,[sp,#96]
ldp x19,x20,[sp,#112]
ldp x21,x22,[sp,#128]
ldp x23,x24,[sp,#144]
add sp,sp,#192
subs xzr,xzr,xzr
mov x1,xzr
mov x0,xzr
