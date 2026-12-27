.intel_syntax noprefix
.text
movdqu xmm0,[rax]
mov edx,13
add rcx,224
movdqu xmm1,[rcx]
pxor xmm0,xmm1
1:
sub rcx,16
movdqu xmm1,[rcx]
aesimc xmm1,xmm1
aesdec xmm0,xmm1
dec edx
jnz 1b
sub rcx,16
movdqu xmm1,[rcx]
aesdeclast xmm0,xmm1
movdqu [rax],xmm0
pxor xmm0,xmm0
pxor xmm1,xmm1
xor eax,eax
