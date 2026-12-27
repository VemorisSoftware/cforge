# Compresión de SHA-512 (FIPS 180-4) para x86-64, solo con SSE2.
#
#   rax → [estado: 8 palabras][dirección de los datos][cuántos bloques de 128 bytes]
#         [destino del resumen, o 0]: ahí deja el estado final en big endian
#   rcx → la tabla K (80 palabras)
#
# El estado vive en r8..r15 y las 16 palabras vigentes del mensaje en
# xmm0..xmm7, de a dos: ningún valor que dependa de los datos pasa por la
# memoria entre que se lee el bloque y se suma el estado final. Las
# rotaciones son de cantidad fija y las únicas ramas cuentan rondas y bloques.
# La pila guarda solo los registros de quien llama (en Windows xmm6..xmm15,
# rbx, rbp, rsi y rdi son de quien llama), una vez al entrar.
.intel_syntax noprefix
.text

# Una ronda; en rdx, W + K. Usa rax, rcx y rdx.
.macro RONDA a b c d e f g h
add \h,rdx
mov rax,\e
ror rax,23
xor rax,\e
ror rax,4
xor rax,\e
ror rax,14
add \h,rax
mov rcx,\f
xor rcx,\g
and rcx,\e
xor rcx,\g
add \h,rcx
add \d,\h
mov rax,\a
ror rax,5
xor rax,\a
ror rax,6
xor rax,\a
ror rax,28
add \h,rax
mov rcx,\a
and rcx,\b
add \h,rcx
mov rdx,\a
xor rdx,\b
and rdx,\c
add \h,rdx
.endm

# Dos rondas con las palabras de x0 y, en su lugar, las dos que van 16 más
# adelante: W[t] = W[t-16] + s0(W[t-15]) + W[t-7] + s1(W[t-2]).
.macro PAR n x0 x1 x4 x5 x7 a b c d e f g h
movdqu xmm8,[rbx+16*\n]
paddq xmm8,\x0
movq rdx,xmm8
RONDA \a \b \c \d \e \f \g \h
punpckhqdq xmm8,xmm8
movq rdx,xmm8
RONDA \h \a \b \c \d \e \f \g
movdqa xmm8,\x0
shufpd xmm8,\x1,1
movdqa xmm9,xmm8
movdqa xmm10,xmm8
psrlq xmm8,7
psrlq xmm9,1
pxor xmm8,xmm9
psrlq xmm9,7
pxor xmm8,xmm9
psllq xmm10,56
pxor xmm8,xmm10
psllq xmm10,7
pxor xmm8,xmm10
paddq \x0,xmm8
movdqa xmm8,\x4
shufpd xmm8,\x5,1
paddq \x0,xmm8
movdqa xmm8,\x7
movdqa xmm9,\x7
movdqa xmm10,\x7
psrlq xmm8,6
psrlq xmm9,19
pxor xmm8,xmm9
psrlq xmm9,42
pxor xmm8,xmm9
psllq xmm10,3
pxor xmm8,xmm10
psllq xmm10,42
pxor xmm8,xmm10
paddq \x0,xmm8
.endm

# Dos palabras big endian del bloque a un registro.
.macro LEER n x
mov rax,[rbp+16*\n]
mov rcx,[rbp+16*\n+8]
bswap rax
bswap rcx
movq \x,rax
movq xmm8,rcx
punpcklqdq \x,xmm8
.endm

sub rsp,264
mov [rsp+160],rbx
mov [rsp+168],rbp
mov [rsp+176],rsi
mov [rsp+184],rdi
mov [rsp+192],r8
mov [rsp+200],r9
mov [rsp+208],r10
mov [rsp+216],r11
mov [rsp+224],r12
mov [rsp+232],r13
mov [rsp+240],r14
mov [rsp+248],r15
movdqu [rsp],xmm6
movdqu [rsp+16],xmm7
movdqu [rsp+32],xmm8
movdqu [rsp+48],xmm9
movdqu [rsp+64],xmm10
mov rsi,rax
mov [rsp+80],rcx
add rcx,640
mov [rsp+88],rcx
mov rbp,[rsi+64]
mov rdi,[rsi+72]
mov r8,[rsi]
mov r9,[rsi+8]
mov r10,[rsi+16]
mov r11,[rsi+24]
mov r12,[rsi+32]
mov r13,[rsi+40]
mov r14,[rsi+48]
mov r15,[rsi+56]
test rdi,rdi
jz 3f
1:
mov rbx,[rsp+80]
LEER 0 xmm0
LEER 1 xmm1
LEER 2 xmm2
LEER 3 xmm3
LEER 4 xmm4
LEER 5 xmm5
LEER 6 xmm6
LEER 7 xmm7
2:
PAR 0 xmm0 xmm1 xmm4 xmm5 xmm7 r8 r9 r10 r11 r12 r13 r14 r15
PAR 1 xmm1 xmm2 xmm5 xmm6 xmm0 r14 r15 r8 r9 r10 r11 r12 r13
PAR 2 xmm2 xmm3 xmm6 xmm7 xmm1 r12 r13 r14 r15 r8 r9 r10 r11
PAR 3 xmm3 xmm4 xmm7 xmm0 xmm2 r10 r11 r12 r13 r14 r15 r8 r9
PAR 4 xmm4 xmm5 xmm0 xmm1 xmm3 r8 r9 r10 r11 r12 r13 r14 r15
PAR 5 xmm5 xmm6 xmm1 xmm2 xmm4 r14 r15 r8 r9 r10 r11 r12 r13
PAR 6 xmm6 xmm7 xmm2 xmm3 xmm5 r12 r13 r14 r15 r8 r9 r10 r11
PAR 7 xmm7 xmm0 xmm3 xmm4 xmm6 r10 r11 r12 r13 r14 r15 r8 r9
sub rbx,-128
cmp rbx,[rsp+88]
jne 2b
add r8,[rsi]
add r9,[rsi+8]
add r10,[rsi+16]
add r11,[rsi+24]
add r12,[rsi+32]
add r13,[rsi+40]
add r14,[rsi+48]
add r15,[rsi+56]
mov [rsi],r8
mov [rsi+8],r9
mov [rsi+16],r10
mov [rsi+24],r11
mov [rsi+32],r12
mov [rsi+40],r13
mov [rsi+48],r14
mov [rsi+56],r15
sub rbp,-128
dec rdi
jnz 1b
3:
mov rax,[rsi+80]
test rax,rax
jz 4f
bswap r8
bswap r9
bswap r10
bswap r11
bswap r12
bswap r13
bswap r14
bswap r15
mov [rax],r8
mov [rax+8],r9
mov [rax+16],r10
mov [rax+24],r11
mov [rax+32],r12
mov [rax+40],r13
mov [rax+48],r14
mov [rax+56],r15
4:
# Nada que dependa de los datos queda en los registros.
pxor xmm0,xmm0
pxor xmm1,xmm1
pxor xmm2,xmm2
pxor xmm3,xmm3
pxor xmm4,xmm4
pxor xmm5,xmm5
xor ecx,ecx
xor edx,edx
mov rbx,[rsp+160]
mov rbp,[rsp+168]
mov rsi,[rsp+176]
mov rdi,[rsp+184]
mov r8,[rsp+192]
mov r9,[rsp+200]
mov r10,[rsp+208]
mov r11,[rsp+216]
mov r12,[rsp+224]
mov r13,[rsp+232]
mov r14,[rsp+240]
mov r15,[rsp+248]
movdqu xmm6,[rsp]
movdqu xmm7,[rsp+16]
movdqu xmm8,[rsp+32]
movdqu xmm9,[rsp+48]
movdqu xmm10,[rsp+64]
add rsp,264
xor eax,eax
