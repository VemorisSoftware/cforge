# Poly1305 (RFC 8439) para x86-64, con enteros de 64 bits.
#
#   rax → [clave: r (16 bytes) y s (16)][datos][bloques de 16][último bloque
#         incompleto, ya con su byte 1 y ceros, o 0 si no hay]
#   rcx → destino de la etiqueta (16 bytes)
#
# h = r10:r9:r8 (130 bits), r = r12:r11 y r13 = r1 + r1/4 (los dos bits bajos
# de r1 son cero). La clave se lee una vez y ningún valor intermedio pasa por
# la memoria. La reducción final elige con una máscara, sin ramas.
.intel_syntax noprefix
.text

# h = (h + bloque + alto·2^128) · r mod 2^130 - 5 (parcial)
.macro BLOQUE p alto
add r8,[\p]
adc r9,[\p+8]
adc r10,\alto
mov rax,r8
mul r11
mov r14,rax
mov r15,rdx
mov rax,r9
mul r13
add r14,rax
adc r15,rdx
mov rax,r8
mul r12
mov rbx,rax
mov rbp,rdx
mov rax,r9
mul r11
add rbx,rax
adc rbp,rdx
mov rax,r10
imul rax,r13
add rbx,rax
adc rbp,0
imul r10,r11
add rbx,r15
adc r10,rbp
mov r8,r14
mov r9,rbx
mov rax,r10
mov rdx,r10
and r10d,3
shr rdx,2
and rax,-4
add rax,rdx
add r8,rax
adc r9,0
adc r10,0
.endm

sub rsp,104
mov [rsp],rbx
mov [rsp+8],rbp
mov [rsp+16],rsi
mov [rsp+24],rdi
mov [rsp+32],r8
mov [rsp+40],r9
mov [rsp+48],r10
mov [rsp+56],r11
mov [rsp+64],r12
mov [rsp+72],r13
mov [rsp+80],r14
mov [rsp+88],r15
mov [rsp+96],rax
mov r11,[rax]
mov r12,[rax+8]
mov rdx,0x0FFFFFFC0FFFFFFF
and r11,rdx
mov rdx,0x0FFFFFFC0FFFFFFC
and r12,rdx
mov r13,r12
shr r13,2
add r13,r12
mov rsi,[rax+32]
mov rdi,[rax+40]
xor r8d,r8d
xor r9d,r9d
xor r10d,r10d
test rdi,rdi
jz 2f
1:
BLOQUE rsi 1
add rsi,16
dec rdi
jnz 1b
2:
mov rsi,[rsp+96]
mov rsi,[rsi+48]
test rsi,rsi
jz 3f
BLOQUE rsi 0
3:
# h + 5 ≥ 2^130 ⇔ h ≥ 2^130 - 5: en ese caso vale h + 5 (mod 2^128)
mov rax,r8
mov rdx,r9
mov rbx,r10
add rax,5
adc rdx,0
adc rbx,0
shr rbx,2
neg rbx
xor rax,r8
xor rdx,r9
and rax,rbx
and rdx,rbx
xor r8,rax
xor r9,rdx
mov rsi,[rsp+96]
add r8,[rsi+16]
adc r9,[rsi+24]
mov [rcx],r8
mov [rcx+8],r9
# Nada que dependa de la clave queda en los registros.
xor edx,edx
mov rbx,[rsp]
mov rbp,[rsp+8]
mov rsi,[rsp+16]
mov rdi,[rsp+24]
mov r8,[rsp+32]
mov r9,[rsp+40]
mov r10,[rsp+48]
mov r11,[rsp+56]
mov r12,[rsp+64]
mov r13,[rsp+72]
mov r14,[rsp+80]
mov r15,[rsp+88]
add rsp,104
xor eax,eax
