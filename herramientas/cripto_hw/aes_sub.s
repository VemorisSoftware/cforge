.intel_syntax noprefix
.text
movd xmm0,eax
pshufd xmm0,xmm0,0
aeskeygenassist xmm1,xmm0,0
movd eax,xmm1
pxor xmm0,xmm0
pxor xmm1,xmm1
