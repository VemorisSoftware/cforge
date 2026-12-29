#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Deduce firmas desde el cuerpo (CFORGE_FIRMAS=deducir), las escribe en una copia y cuenta.
import os,re,subprocess,glob,collections,sys,json,shutil
from concurrent.futures import ThreadPoolExecutor
R=os.path.abspath(os.environ.get('CFORGE_DIR','.'))
DECL=re.compile(r'^[ \t]*(?:(?:publico|privado|estatico|asincrono|async|public|private|static|mut|mover)\s+)*(?:funcion|function)\s+([A-Za-z_]\w*)\s*(?:<[^>(){}]*>)?\s*\(',re.M)
FL=re.compile(r'^firmas: (\S+)\t(\d+)\t(.*?)\t(\S+)$',re.M)
def sin_comentarios(s):
    # deja el largo igual; borra // … hasta el fin de línea fuera de textos
    out=[]; i=0; n=len(s); en=None
    while i<n:
        c=s[i]
        if en:
            out.append(c)
            if c=='\\' and i+1<n: out.append(s[i+1]); i+=2; continue
            if c==en: en=None
            i+=1; continue
        if c in '"\'': en=c; out.append(c); i+=1; continue
        if c=='/' and i+1<n and s[i+1]=='/':
            j=s.find('\n',i); j=n if j<0 else j
            out.append(' '*(j-i)); i=j; continue
        out.append(c); i+=1
    return ''.join(out)
def correr(f,cwd,std,desde=None):
    env=dict(os.environ,CFORGE_ARBOL='1',CFORGE_AVISOS_7='0',CFORGE_AVISOS_OBSOLETAS='0',CFORGE_FIRMAS='deducir')
    for k in ('CFORGE_MOVIMIENTOS','CFORGE_DESCONOCIDO'): env.pop(k,None)
    if std: env['CFORGE_STDLIB']=std
    else: env.pop('CFORGE_STDLIB',None)
    if desde: env['CFORGE_FIRMAS_DESDE']=str(desde)
    try: r=subprocess.run([R+'/cforge','check',f],capture_output=True,text=True,errors='replace',env=env,timeout=120,cwd=cwd)
    except subprocess.TimeoutExpired: return None
    return FL.findall(r.stdout+r.stderr)
def cierre(s,i):
    # i: posición de «(»; devuelve la de su «)»
    d=0; en=None; n=len(s)
    while i<n:
        c=s[i]
        if en:
            if c=='\\': i+=2; continue
            if c==en: en=None
        elif c in '"\'': en=c
        elif c in '([{': d+=1
        elif c in ')]}':
            d-=1
            if d==0: return i
        i+=1
    return -1
def partir(s):
    # separa por comas del nivel de arriba; devuelve [(ini, fin)]
    r=[]; d=0; en=None; ini=0
    for i,c in enumerate(s):
        if en:
            if c==en and s[i-1]!='\\': en=None
        elif c in '"\'': en=c
        elif c in '([{<': d+=1
        elif c in ')]}>': d-=1
        elif c==',' and d==0: r.append((ini,i)); ini=i+1
    r.append((ini,len(s))); return r
def procesar(f,cwd,std):
    src=open(f,encoding='utf-8',errors='replace').read()
    limpio=sin_comentarios(src)
    decls=[(m.group(1),m.end()-1,limpio.count('\n',0,m.start())+1+ (1 if limpio[m.start()]=='\n' else 0)) for m in DECL.finditer(limpio)]
    res={'archivo':f,'funciones':len(decls),'alineado':True}
    if not decls: res.update(params=collections.Counter(),rets=collections.Counter(),completas=0,ya=0,texto=src,cambios=0); return res
    todo=correr(f,cwd,std)
    if todo is None or len(todo)<len(decls) or [x[0] for x in todo[-len(decls):]]!=[d[0] for d in decls]:
        res['alineado']=False; res.update(params=collections.Counter(),rets=collections.Counter(),completas=0,ya=0,texto=src,cambios=0); return res
    # línea de la primera función propia en el programa armado y en el archivo
    m0=DECL.search(limpio); linea_src=limpio.count('\n',0,m0.start(1))+1
    desde=int(todo[-len(decls)][1])-linea_src+1
    fs=correr(f,cwd,std,desde)
    if fs is None or [x[0] for x in fs[-len(decls):]]!=[d[0] for d in decls]:
        res['alineado']=False; res.update(params=collections.Counter(),rets=collections.Counter(),completas=0,ya=0,texto=src,cambios=0); return res
    fs=fs[-len(decls):]
    P=collections.Counter(); Rt=collections.Counter(); completas=0; ya=0; ins=[]; det=[]; medias=0; previas=0; nada=0
    for (nombre,par,_),(_,_,ps,ret) in zip(decls,fs):
        n0=len(ins); fin=cierre(limpio,par)
        segs=partir(limpio[par+1:fin]) if fin>par+1 and limpio[par+1:fin].strip() else []
        lista=[x for x in ps.split(',') if x] if ps else []
        ok=True; habia=True
        if len(lista)!=len(segs): P['sin alinear']+=len(lista); ok=False; habia=False
        else:
            for (a,b),x in zip(segs,lista):
                pn,_,pt=x.partition('=')
                marca=pt.endswith('&'); pt=pt.rstrip('&')
                if pt=='=': P['ya tenía tipo']+=1; continue
                habia=False
                if pt in ('?','??'): P['no se puede deducir']+=1; ok=False; continue
                if pt.startswith('!'): P['usos que se contradicen']+=1; ok=False; continue
                P['deducido']+=1
                seg=limpio[par+1+a:par+1+b]
                mm=re.search(r'\b'+re.escape(pn)+r'\b',seg)
                if not mm or re.match(r'\s*:',seg[mm.end():]): P['deducido']-=1; P['sin alinear']+=1; ok=False; continue
                ins.append((par+1+a+mm.end(),': '+pt)); det.append((nombre,pn,pt))
        if ret=='=': Rt['ya tenía tipo']+=1
        else:
            habia=False
            if ret=='-': Rt['no entrega nada']+=1
            elif ret=='?': Rt['no se puede deducir']+=1; ok=False
            elif ret=='!': Rt['entrega tipos distintos']+=1; ok=False
            elif ret=='n': Rt['a veces entrega nulo o nada']+=1; ok=False
            else:
                Rt['deducido']+=1
                if fin>0 and not re.match(r'\s*:',limpio[fin+1:fin+40]): ins.append((fin+1,': '+ret)); det.append((nombre,'(retorno)',ret))
        if habia: ya+=1
        elif ok: completas+=1
        elif len(ins)>n0: medias+=1
        elif ret=='=' or any(x.partition('=')[2].rstrip('&')=='=' for x in lista): previas+=1
        else: nada+=1
    t=src
    for pos,txt in sorted(ins,reverse=True): t=t[:pos]+txt+t[pos:]
    res.update(params=P,rets=Rt,completas=completas,ya=ya,texto=t,cambios=len(ins),det=det,medias=medias,previas=previas,nada=nada)
    return res
if __name__=='__main__':
    patron=sys.argv[1]; salida=sys.argv[2]; std_modo=os.environ.get('STD')
    fs=sorted(set(glob.glob(R+'/'+patron,recursive=True)))
    def uno(f): return procesar(f, R if std_modo else os.path.dirname(f), None if std_modo else R+'/stdlib')
    with ThreadPoolExecutor(2) as ex: res=list(ex.map(uno,fs))
    P=collections.Counter(); Rt=collections.Counter(); fun=0; comp=0; ya=0; mal=[]; cambios=0
    os.makedirs(salida,exist_ok=True)
    for r in res:
        rel=os.path.relpath(r['archivo'],R); dst=os.path.join(salida,rel); os.makedirs(os.path.dirname(dst),exist_ok=True)
        open(dst,'w',encoding='utf-8').write(r['texto'])
        if not r['alineado']: mal.append(rel); continue
        P+=r['params']; Rt+=r['rets']; fun+=r['funciones']; comp+=r['completas']; ya+=r['ya']; cambios+=r['cambios']
    print('archivos',len(fs),'· sin alinear',len(mal),mal[:10])
    print('funciones',fun,'· ya tenían la firma completa',ya,'· firma completa escrita sola',comp,'· quedan señaladas',fun-ya-comp)
    print('a medias',sum(r.get('medias',0) for r in res),'· solo con lo que ya declaraban',sum(r.get('previas',0) for r in res),'· sin nada',sum(r.get('nada',0) for r in res))
    print('parámetros:',dict(P)); print('retornos:',dict(Rt)); print('tipos escritos:',cambios)
    json.dump({os.path.relpath(r['archivo'],R):{'funciones':r['funciones'],'ya':r['ya'],'completas':r['completas'],'cambios':r['cambios'],'alineado':r['alineado'],'medias':r.get('medias',0),'previas':r.get('previas',0),'nada':r.get('nada',0),'det':r.get('det',[])} for r in res},open(salida+'/firmas.json','w'))
