import re,glob,os
exec(open('/tmp/m8/build.py').read().split("emit(FT,'feat'); emit(ST,'spells')")[0])
def s(i):
    try: return newtlk[int(i)-B0][3].decode('cp1252')
    except: return None
eng=lambda d:d and re.search(r'\b(the|you|your)\b',d,re.I)
# clases habilitadas
cl={}
L=open('/tmp/m8/out.ok/classes.2da',encoding='latin-1').read().split('\n')
cols=L[2].split()
import shlex
for l in L[3:]:
    if not l.strip(): continue
    p=shlex.split(l,posix=False); d=dict(zip(cols,p[1:]))
    if d.get('PlayerClass')=='1' and d.get('FeatsTable','****')!='****': cl[d['Label']]=d['FeatsTable'].lower()
usadas={}
for c,t in cl.items():
    fn='/tmp/m8/out.ok/%s.2da'%t
    if not os.path.exists(fn): continue
    M=open(fn,encoding='latin-1').read().split('\n'); mc=M[2].split()
    for l in M[3:]:
        if not l.strip(): continue
        p=shlex.split(l,posix=False); d=dict(zip(mc,p[1:]))
        try: usadas.setdefault(int(d['FeatIndex']),set()).add(c)
        except: pass
sel={}; clase={}
for f,r in FT.rows.items():
    d=s(r.get('description',E)); n=s(r.get('feat',E))
    if not(n and eng(d)) or n.startswith('Sanctify Martial'): continue
    if r.get('allclassescanuse')=='1': sel.setdefault(d,[]).append((f,n))
    elif f in usadas: clase.setdefault(d,[]).append((f,n))
print('clases',len(cl),'sel',len(sel),'clase',len(clase),'filas',sum(map(len,clase.values())),'chars',sum(map(len,clase)))
def p(d,l,m): print(l[0][0],len(l),l[0][1],'::',re.sub(r'\s+',' ',d).replace('Type of Feat:','T:').replace('Prerequisite','Pre')[:m])
pass
for d,l in sorted(clase.items(),key=lambda x:(len(x[0])))[:130]: p(d,l,330)
