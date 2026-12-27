.intel_syntax noprefix
.text
push rbx
push rax
xor ecx,ecx
cpuid
pop rdx
test rdx,rdx
jz 1f
shl rbx,32
mov eax,ecx
or rax,rbx
1:
pop rbx
