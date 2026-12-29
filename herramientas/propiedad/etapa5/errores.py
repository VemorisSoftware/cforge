#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Guarda en crudo los errores y los «sin decidir» de cada archivo, con y sin la regla.
import os,re,subprocess,glob,sys,json
from concurrent.futures import ThreadPoolExecutor
R=os.path.abspath(os.environ.get('CFORGE_DIR','.'))
E=re.compile(r'^movimientos: (E\d+) línea (\d+) · (.*?) · «(.*?)»',re.M)
D=re.compile(r'^movimientos: duda (\d+) · (.*?) · «(.*?)»',re.M)
raiz,patron,std,sal=sys.argv[1],sys.argv[2],sys.argv[3]=='std',sys.argv[4]
def una(f,regla):
    env={k:v for k,v in os.environ.items() if not k.startswith('CFORGE_')}
    env.update(CFORGE_ARBOL='1',CFORGE_MOVIMIENTOS='2',CFORGE_AVISOS_7='0')
    if not std: env['CFORGE_STDLIB']=R+'/stdlib'
    if regla: env['CFORGE_DESCONOCIDO']=os.environ.get('MODO','dueno')
    args=[R+'/cforge','check',f] if std else [R+'/cforge','check','--propiedad','--todos',f]
    r=subprocess.run(args,capture_output=True,text=True,errors='replace',env=env,timeout=120,cwd=raiz if std else os.path.dirname(f))
    o=r.stdout+r.stderr
    if 'movimientos: ok' not in o: return {'mal':[l for l in o.splitlines() if 'error' in l.lower()][:2]}
    return {'e':sorted(set(E.findall(o))),'d':sorted(set(D.findall(o)))}
def correr(f):
    src=open(f,encoding='utf-8',errors='replace').read()
    p=set(re.findall(r'(?:funcion|function|fn)\s+(\w+)',src))|{'(programa)'}
    r={}
    for k in (0,1):
        x=una(f,k)
        if 'mal' not in x: x={'e':[e for e in x['e'] if e[2] in p],'d':[d for d in x['d'] if d[1] in p]}
        r[str(k)]=x
    return os.path.relpath(f,raiz),r
fs=sorted(set(glob.glob(raiz+'/'+patron,recursive=True)))
with ThreadPoolExecutor(2) as ex: res=dict(ex.map(correr,fs))
json.dump(res,open(sal,'w'),ensure_ascii=False)
print(sal,len(fs),'sin resultado',sum('mal' in x['0'] or 'mal' in x['1'] for x in res.values()))
