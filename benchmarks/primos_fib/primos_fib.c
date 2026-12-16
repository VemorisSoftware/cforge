#include <stdio.h>
#include <stdint.h>
static int64_t fib(int64_t n){return n<2?n:fib(n-1)+fib(n-2);}
int main(void){int64_t cantidad=0;for(int64_t c=2;c<=200000;c++){int64_t d=2;int primo=1;while(d*d<=c&&primo){if(c%d==0)primo=0;d++;}if(primo)cantidad++;}printf("%lld\n%lld\n",(long long)cantidad,(long long)fib(30));return 0;}
