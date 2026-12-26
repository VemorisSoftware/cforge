.intel_syntax noprefix
.text
movdqu xmm0,[rax]
mov edx,13
movdqu xmm1,[rcx]
pxor xmm0,xmm1
add rcx,16
1:
movdqu xmm1,[rcx]
aesenc xmm0,xmm1
add rcx,16
dec edx
jnz 1b
movdqu xmm1,[rcx]
aesenclast xmm0,xmm1
movdqu [rax],xmm0
pxor xmm0,xmm0
pxor xmm1,xmm1
xor eax,eax
