# ChaCha20 (RFC 8439) para x86-64, solo con SSE2.
#
#   rax → [estado: 16 palabras de 32 bits][datos de entrada][destino]
#   rcx = cuántos bloques de 64 bytes; con 0, HChaCha20: deja en el destino
#         las filas 0 y 3 después de las rondas (32 bytes, sin sumar el estado)
#
# El estado inicial queda en xmm4..xmm7 y el de trabajo en xmm0..xmm3: la
# clave se lee una vez y ningún valor intermedio pasa por la memoria. Las
# rotaciones son de cantidad fija; las ramas cuentan rondas y bloques.
.intel_syntax noprefix
.text

.macro ROTAR x n
movdqa xmm8,\x
psrld \x,32-\n
pslld xmm8,\n
pxor \x,xmm8
.endm

.macro ROTAR16 x
pshuflw \x,\x,0xB1
pshufhw \x,\x,0xB1
.endm

.macro CUARTOS
paddd xmm0,xmm1
pxor xmm3,xmm0
ROTAR16 xmm3
paddd xmm2,xmm3
pxor xmm1,xmm2
ROTAR xmm1 12
paddd xmm0,xmm1
pxor xmm3,xmm0
ROTAR xmm3 8
paddd xmm2,xmm3
pxor xmm1,xmm2
ROTAR xmm1 7
.endm

sub rsp,72
movdqu [rsp],xmm6
movdqu [rsp+16],xmm7
movdqu [rsp+32],xmm8
mov [rsp+48],rsi
mov [rsp+56],rdi
movdqu xmm4,[rax]
movdqu xmm5,[rax+16]
movdqu xmm6,[rax+32]
movdqu xmm7,[rax+48]
mov rsi,[rax+64]
mov rdi,[rax+72]
1:
movdqa xmm0,xmm4
movdqa xmm1,xmm5
movdqa xmm2,xmm6
movdqa xmm3,xmm7
mov edx,10
2:
CUARTOS
pshufd xmm1,xmm1,0x39
pshufd xmm2,xmm2,0x4E
pshufd xmm3,xmm3,0x93
CUARTOS
pshufd xmm1,xmm1,0x93
pshufd xmm2,xmm2,0x4E
pshufd xmm3,xmm3,0x39
dec edx
jnz 2b
test rcx,rcx
jz 3f
paddd xmm0,xmm4
paddd xmm1,xmm5
paddd xmm2,xmm6
paddd xmm3,xmm7
movdqu xmm8,[rsi]
pxor xmm0,xmm8
movdqu xmm8,[rsi+16]
pxor xmm1,xmm8
movdqu xmm8,[rsi+32]
pxor xmm2,xmm8
movdqu xmm8,[rsi+48]
pxor xmm3,xmm8
movdqu [rdi],xmm0
movdqu [rdi+16],xmm1
movdqu [rdi+32],xmm2
movdqu [rdi+48],xmm3
mov edx,1
movd xmm8,edx
paddd xmm7,xmm8
add rsi,64
add rdi,64
dec rcx
jnz 1b
jmp 4f
3:
movdqu [rdi],xmm0
movdqu [rdi+16],xmm3
4:
# Nada que dependa de la clave queda en los registros.
pxor xmm0,xmm0
pxor xmm1,xmm1
pxor xmm2,xmm2
pxor xmm3,xmm3
pxor xmm4,xmm4
pxor xmm5,xmm5
movdqu xmm6,[rsp]
movdqu xmm7,[rsp+16]
movdqu xmm8,[rsp+32]
mov rsi,[rsp+48]
mov rdi,[rsp+56]
add rsp,72
xor eax,eax
