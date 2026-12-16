// crono N prog args...: lanza el programa N veces con posix_spawn (salida a /dev/null)
// y muestra la mediana y el mínimo del tiempo de pared, arranque incluido.
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <time.h>
#include <sys/wait.h>
extern char **environ;
static int cmp(const void*a,const void*b){double x=*(double*)a,y=*(double*)b;return (x>y)-(x<y);}
int main(int c,char**v){int n=atoi(v[1]);double t[100];posix_spawn_file_actions_t fa;posix_spawn_file_actions_init(&fa);posix_spawn_file_actions_addopen(&fa,1,"/dev/null",O_WRONLY,0);
for(int w=0;w<2;w++){pid_t p;posix_spawnp(&p,v[2],&fa,0,v+2,environ);int s;waitpid(p,&s,0);}
for(int i=0;i<n;i++){struct timespec a,b;clock_gettime(CLOCK_MONOTONIC,&a);pid_t p;posix_spawnp(&p,v[2],&fa,0,v+2,environ);int s;waitpid(p,&s,0);clock_gettime(CLOCK_MONOTONIC,&b);t[i]=(b.tv_sec-a.tv_sec)*1e3+(b.tv_nsec-a.tv_nsec)/1e6;}
qsort(t,n,sizeof*t,cmp);printf("mediana %6.1f ms  mínimo %6.1f ms\n",n%2?t[n/2]:(t[n/2-1]+t[n/2])/2,t[0]);return 0;}
