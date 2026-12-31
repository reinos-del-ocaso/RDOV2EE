# Mezcla PRC8 + tablas y TLK propios. Entradas: ./p8 (2da de PRC8), ./ours (2da propios), ./old (2da del PRC viejo)
# y ./activar.json; ajustar las rutas U y P8T antes de correrlo. Ejecutar desde una carpeta de trabajo aparte del repo.
import sys,os,re,json,collections,struct,glob
pass
E='****'; U='/mnt/user-data/uploads/NeverwinterNights/'
TOK=re.compile(r'"[^"]*"|\S+')
class Tab:
    def __init__(s,path):
        L=open(path,'rb').read().decode('cp1252','replace').replace('\r','').split('\n')
        h=1
        while h<len(L) and (not L[h].strip() or L[h].upper().startswith('DEFAULT')): h+=1
        s.default=[l for l in L[1:h] if l.upper().startswith('DEFAULT')]
        s.cols=L[h].split(); s.low=[c.lower() for c in s.cols]; s.rows={}
        for l in L[h+1:]:
            v=TOK.findall(l)
            if not v or not v[0].isdigit(): continue
            r=[x.strip('"') or E for x in v[1:]]
            s.rows[int(v[0])]=dict(zip(s.low,r+[E]*(len(s.cols)-len(r))))
    def write(s,path):
        out=['2DA V2.0']+(s.default[:1] or [''])+[' '.join(s.cols)]
        for i in range(max(s.rows)+1 if s.rows else 0):
            r=s.rows.get(i,{})
            vals=[str(r.get(c,E)) for c in s.low]
            out.append('%d %s'%(i,' '.join('"%s"'%v if (' ' in v or '\t' in v) else v for v in vals)))
        open(path,'wb').write(('\r\n'.join(out)+'\r\n').encode('cp1252','replace'))
def T_(d,n):
    p=d+'/'+n+'.2da'
    return Tab(p) if os.path.exists(p) else None
def norm(s): return re.sub(r'[^a-z0-9]','',(s or '').lower().replace('****',''))
def empty(r):
    if not r: return True
    l=r.get('label','x').lower()
    if l in('deleted','user','reserved') or 'reservedfor' in l: return True
    return all(v==E for k,v in r.items() if k!='label')
OUT='out'; os.makedirs(OUT,exist_ok=True)
for f in glob.glob(OUT+'/*'): os.remove(f)
rep=collections.defaultdict(list)

# ---------- TLK ----------
def rtlk(p):
    b=open(p,'rb').read(); n,so=struct.unpack_from('<II',b,12); ents=[]
    for i in range(n):
        fl,snd,vv,pv,off,sz,ln=struct.unpack_from('<I16sIIIIf',b,20+i*40)
        ents.append((fl,snd,ln,b[so+off:so+off+sz] if fl&1 else b''))
    return b[:12],ents
def wtlk(p,head,ents):
    so=20+40*len(ents); tab=[]; data=bytearray()
    for fl,snd,ln,s in ents:
        tab.append(struct.pack('<I16sIIIIf',fl,snd,0,0,len(data),len(s),ln)); data+=s
    open(p,'wb').write(head+struct.pack('<II',len(ents),so)+b''.join(tab)+bytes(data))
P8T='/tmp/prc8src/prc8/nwn/nwnprc/trunk/tlk/'
rdo_head,rdo=rtlk(U+'rdo-trabajo/tlk-limpio/rdo_v1.tlk')
_,oldprc=rtlk(U+'NWN/tlk/prc_consortium.tlk')
_,p8t=rtlk(P8T+'prc8_consortium.tlk')
_,den=rtlk(P8T+'dialog.tlk')
es=None
for c in ('tlk-base-ee-es/dialog.tlk',):
    for base in (U+'rdo-trabajo/',):
        if os.path.exists(base+c): es=rtlk(base+c)[1]
B0=16777216
def txt(a,i): return a[i][3] if 0<=i<len(a) else b''
# entradas de rdo_v1 reutilizadas para texto propio (no son traduccion de PRC8)
CUSTOM=set()
for p in glob.glob('ours/*.2da'):
    n_=os.path.basename(p)[:-4]; o_=T_('ours',n_); b_=T_('old',n_)
    for i,r in o_.rows.items():
        br=b_.rows.get(i,{}) if b_ else {}
        for c,v in r.items():
            if v.isdigit() and int(v)>=B0 and br.get(c,E)!=v:
                k=int(v)-B0
                if txt(oldprc,k) and txt(rdo,k)!=txt(oldprc,k): CUSTOM.add(k)
# entradas cuyo largo no corresponde a una traduccion (nombre <-> descripcion)
for k in range(min(len(oldprc),len(rdo))):
    a_,b_=txt(oldprc,k),txt(rdo,k)
    if a_ and b_ and ((len(a_)<60 and len(b_)>200) or (len(a_)>200 and len(b_)<60)): CUSTOM.add(k)
# (12/2026) un "texto traducido" que es el ingles de OTRA entrada es un desfase, no una traduccion
_INGLES={t[3].strip() for t in oldprc if t[3]}|{t[3].strip() for t in p8t if t[3]}
def _desfase(a,b):
    if b.startswith('Herencia Drac'.encode('cp1252')) and b'Heritage' not in a: return True   # hueco con texto propio
    return bool(b) and a.strip()!=b.strip() and b.strip() in _INGLES
tr={}
for i in range(min(len(oldprc),len(rdo))):
    a,b=oldprc[i][3],rdo[i][3]
    if a and b and a!=b and i not in CUSTOM and not _desfase(a,b): tr.setdefault(a.strip(),b)
if es:
    for i in range(min(len(den),len(es))):
        a,b=den[i][3],es[i][3]
        if a and b and a!=b: tr.setdefault(a.strip(),b)
newtlk=list(rdo); cache={}; pend={}
def ref8(v):
    """strref tomado de PRC8 -> strref valido en rdo_v1"""
    if not v.isdigit() or int(v)<B0: return v
    n=int(v)-B0
    if n in cache: return cache[n]
    s=txt(p8t,n)
    if not s: r=v
    elif txt(oldprc,n)==s and txt(rdo,n) and n not in CUSTOM and not _desfase(s,txt(rdo,n)): r=v
    else:
        t=tr.get(s.strip())
        k=len(newtlk); fl,snd,ln,_=p8t[n]
        newtlk.append((fl|1,snd,ln,t if t else s))
        if not t: pend[k]=s.decode('cp1252','replace')
        r=str(B0+k)
    cache[n]=r; return r
STRCOLS={'name','description','feat','spelldesc','altmessage','lower','plural','strref','desc','namestrref','descstrref','stringref','gamestrref','string_ref','shortname','namegender','converName'.lower(),'convername','convernamelower','namelower','nameplural','biography','dmg_desc'}
def fix_refs(row,cols):
    return {c:(ref8(v) if c in cols else v) for c,v in row.items()}
def p8tab(n):
    t=T_('p8',n)
    if t:
        for r in t.rows.values():
            for c,v in r.items():
                if c in STRCOLS and v.isdigit() and int(v)>=B0: r[c]=ref8(v)
    return t
def oldtab(n): return T_('old',n)

# ---------- habilidades: PRC8 -> nuestras ----------
SK={0:34,27:36,28:27,30:37,32:28,37:29,7:43}
def sk(v): return str(SK.get(int(v),int(v))) if v.isdigit() else v

def threeway(o,t,b,cols,refcols=()):
    """celda: nuestra si la cambiamos respecto del PRC viejo; si no, PRC8"""
    r={}
    for c in cols:
        ov=o.get(c,E) if o else E; tv=t.get(c,None) if t else None; bv=b.get(c,E) if b else E
        if tv is None: r[c]=ov
        elif ov.lower()!=bv.lower() and ov!=E: r[c]=ov
        else: r[c]=tv
    return r
def merged_cols(t,o):
    cols=list(t.cols); 
    for c in o.cols:
        if c.lower() not in t.low: cols.append(c)
    t.cols=cols; t.low=[c.lower() for c in cols]

# ---------- feat ----------
OFFSET=21800
FO,FT,FB=T_('ours','feat'),p8tab('feat'),oldtab('feat')
merged_cols(FT,FO)
def index(t,keys):
    ix={k:collections.defaultdict(list) for k in keys}
    for i,r in t.rows.items():
        if empty(r): continue
        for k in keys:
            if norm(r.get(k)): ix[k][norm(r.get(k))].append(i)
    return ix
fx=index(FT,['constant','label'])
def custom_feat(i): return i==3646 or 5200<=i<=5350
fmap={}; fsrc={}; FCUST=set()
for i,o in sorted(FO.rows.items()):
    if empty(o): continue
    t=FT.rows.get(i)
    j=None
    if t and not empty(t) and any(norm(o.get(k)) and norm(o.get(k))==norm(t.get(k)) for k in('constant','label')): j=i
    else:
        for k in('constant','label'):
            c=fx[k].get(norm(o.get(k)))
            if norm(o.get(k)) and c and len(c)==1: j=c[0]; break
    if j is None and not norm(o.get('label')) and t and not empty(t): fmap[i]=i; continue
    if j is not None:
        fmap[i]=j
        if i==j or j not in fsrc: fsrc[j]=i
    elif custom_feat(i) and i!=5322:  # propias (Carga se reemplaza por la de PRC8)
        FCUST.add(i)
        fmap[i]=i if empty(t) else i+OFFSET
        rep['dote propia'].append('%d->%d %s'%(i,fmap[i],o['label']))
    else: rep['dote vieja sin equivalente en PRC8'].append('%d %s'%(i,o['label']))
DEAD={i for i,r in FO.rows.items() if not empty(r)}-set(fmap)
def fm(v):
    if not v.isdigit(): return v
    i=int(v)
    if i in DEAD: return E
    return str(fmap.get(i,i))
FREF=['prereqfeat1','prereqfeat2','orreqfeat0','orreqfeat1','orreqfeat2','orreqfeat3','orreqfeat4','successor']
def ofeat(r): return {c:(fm(v) if c in FREF else v) for c,v in r.items()}
# ---------- spells ----------
SO,ST,SB=T_('ours','spells'),p8tab('spells'),oldtab('spells')
merged_cols(ST,SO)
sx=index(ST,['label'])
SPOFF=max(ST.rows)+200
def custom_spell(i): return i==840 or 3300<=i<=3335 or 4072<=i<=4091
smap={}; ssrc={}; nxt=SPOFF; SCUST=set()
for i,o in sorted(SO.rows.items()):
    if empty(o): continue
    t=ST.rows.get(i); j=None
    if t and not empty(t) and norm(o.get('label'))==norm(t.get('label')): j=i
    elif not custom_spell(i):
        c=sx['label'].get(norm(o.get('label')))
        if c and len(c)==1: j=c[0]
    if j is not None:
        smap[i]=j
        if i==j or j not in ssrc: ssrc[j]=i
    elif custom_spell(i):
        SCUST.add(i)
        if empty(t): smap[i]=i
        else: smap[i]=nxt; nxt+=1
        rep['conjuro propio'].append('%d->%d %s'%(i,smap[i],o['label']))
    else: rep['conjuro viejo sin equivalente en PRC8'].append('%d %s'%(i,o['label']))
def sm(v):
    if not v.isdigit(): return v
    return str(smap.get(int(v),int(v)))
SREF=['master','subradspell1','subradspell2','subradspell3','subradspell4','subradspell5','counter1','counter2']
def ospell(r): return {c:(sm(v) if c in SREF else (fm(v) if c=='featid' else v)) for c,v in r.items()}
for i,j in sorted(smap.items()):
    o=ospell(SO.rows[i])
    if ssrc.get(j)==i:
        ob=SB.rows.get(i)
        ST.rows[j]=threeway(o,ST.rows[j],ospell(ob) if ob else None,ST.low)
    elif i in SCUST: ST.rows[j]={c:o.get(c,E) for c in ST.low}
for n in (FO,):
    pass
# feat
for r in FT.rows.values():
    for c in ('reqskill','reqskill2'):
        if r.get(c,E)!=E: r[c]=sk(r[c])
for i,j in sorted(fmap.items()):
    o=ofeat(FO.rows[i])
    if 'spellid' in o: o['spellid']=sm(o['spellid'])
    if fsrc.get(j)==i:
        ob=FB.rows.get(i)
        if ob: 
            ob=ofeat(ob); ob['spellid']=sm(ob.get('spellid',E))
        FT.rows[j]=threeway(o,FT.rows[j],ob,FT.low)
    elif i in FCUST: FT.rows[j]={c:o.get(c,E) for c in FT.low}

def feat_id(lbl):
    c=[i for i,r in FT.rows.items() if norm(r.get('label'))==norm(lbl) or norm(r.get('constant'))==norm(lbl)]
    return c[0] if c else None
IK=feat_id('FEAT_IMPROVED_KNOCKDOWN'); IT=[i for i,r in FT.rows.items() if norm(r.get('label')) in('improvedtrip','featimprovedtrip')]
for r in FT.rows.values():
    for c in FREF:
        if r.get(c,E).isdigit():
            if int(r[c]) in IT and IK is not None: r[c]=str(IK)
            elif r[c]=='44' and empty(FT.rows.get(44)): r[c]=str(fmap.get(5311,5311))
rep['info'].append('Derribo mejorado=%s Improved Trip=%s'%(IK,IT))

# ---------- clases ----------
CO,CT,CB=T_('ours','classes'),p8tab('classes'),oldtab('classes')
merged_cols(CT,CO)
TAKE={176,30,52,39,31,83,167,51,91,133,118,120,56,71}
KEEP={28,36,82}
GONE={69,87,164,180,251,113,125,156,69000,85,119,253,72,73,74,75,76,77,78,172}
# Eye of Gruumsh (180) y Shou Disciple (164) pasan a las filas 39 y 40 del PRC8 (las suyas quedan para Verdant Lord y Plant, apagadas)
for a,b in ((180,39),(164,40)):
    for T in (CO,CB):
        if T and a in T.rows: T.rows[b]=dict(T.rows[a])
enabled=set(i for i,r in CO.rows.items() if r.get('playerclass')=='1' and i not in GONE)|{176,71}
keepwhole=set()
for i,r in CT.rows.items():
    if i not in enabled: r['playerclass']='0'
for i in sorted(enabled):
    if i in (71,176):
        CT.rows[i]['playerclass']='1'; continue
    o=CO.rows[i]; t=CT.rows.get(i); b=CB.rows.get(i) if CB else None
    if i in keepwhole or empty(t): CT.rows[i]={c:o.get(c,E) for c in CT.low}
    else:
        CT.rows[i]=threeway(o,t,b,CT.low); CT.rows[i]['playerclass']='1'
        CT.rows[i]['skillstable']=o.get('skillstable',CT.rows[i]['skillstable'])
        if i not in TAKE: CT.rows[i]['prereqtable']=o.get('prereqtable',E) if 'prereqtable' in o else CT.rows[i].get('prereqtable',E)
CT.rows[100]['arcspelllvlmod']='1'
CT.rows[30]['memorizesspells']='0'; CT.rows[30]['spellknowntable']='CLS_SPKN_ASASIN'

# ---------- tablas por clase ----------
done=set()
def emit(t,n): t.write(OUT+'/'+n+'.2da'); done.add(n)
def remap_tab(t,cols,f):
    for r in t.rows.values():
        for c in cols:
            if c in r: r[c]=f(r[c])
DROPFEAT={i for i,r in FT.rows.items() if norm(r.get('label')) in('prcoptions','featprcoptions','shadowwalkerrites','variedfightingstyles','improvedtrip')}|{fmap.get(5322,5322)}
EXTRA={str(fmap.get(5333,5333)),str(fmap.get(5334,5334))}
for i in sorted(enabled):
    r=CT.rows[i]; o=CO.rows.get(i,{})
    name=r.get('featstable',E).lower()
    oname=o.get('featstable',E).lower() if i not in (71,176) else E
    if name==E: continue
    ot=T_('ours',oname) if oname!=E else None
    if ot: remap_tab(ot,['featindex'],fm)
    pt=p8tab(name)
    if i in keepwhole or i in KEEP or pt is None: res=ot
    elif ot is None: res=pt
    else:
        res=pt; have={x.get('featindex') for x in pt.rows.values()}
        for k,row in sorted(ot.rows.items()):
            fi=row.get('featindex',E)
            if fi==E or fi in have or not fi.isdigit(): continue
            if empty(FT.rows.get(int(fi))): continue
            if i in TAKE and fi not in EXTRA: continue
            res.rows[max(res.rows)+1]={c:row.get(c,E) for c in res.low}; have.add(fi)
    if res is None: rep['sin tabla de dotes'].append('%d %s'%(i,name)); continue
    rows=[x for k,x in sorted(res.rows.items()) if not (x.get('featindex','').isdigit() and int(x['featindex']) in DROPFEAT)]
    res.rows=dict(enumerate(rows)); r['featstable']=name.upper(); emit(res,name)
    # habilidades de clase: las nuestras; clase nueva: PRC8 adaptada
    st=r.get('skillstable',E).lower()
    if st!=E:
        s=T_('ours',st)
        if s is None:
            s=p8tab(st)
            if s: remap_tab(s,['skillindex'],sk)
        if s: emit(s,st)
    pr=r.get('prereqtable',E).lower()
    if pr!=E:
        p=T_('ours',pr) if i not in(71,176) else None
        if p:
            for x in p.rows.values():
                if x.get('reqtype') in('FEAT','FEATOR','FEATOR2'): x['reqparam1']=fm(x.get('reqparam1',E))
        else:
            p=p8tab(pr)
            if p:
                for x in p.rows.values():
                    if x.get('reqtype') in('SKILL',): x['reqparam1']=sk(x.get('reqparam1',E))
        if p: emit(p,pr)
KEPT={CT.rows[i].get('featstable',E).lower() for i in KEEP|keepwhole}
for n in KEPT:
    t=T_('ours',n)
    if t and n not in done: remap_tab(t,['featindex'],fm); emit(t,n)
    done.add(n)
# tablas de clase nuestras que sigan en uso (dotes extra)
for i in enabled:
    for c in ('bonusfeatstable','spellgaintable','spellknowntable','attackbonustable','savingthrowtable'):
        n=CT.rows[i].get(c,E).lower()
        if n==E or n in done: continue
        o,t=T_('ours',n),p8tab(n)
        if o and c=='bonusfeatstable': emit(o,n)

# ---------- visibilidad de dotes generales nuevas ----------
act=set()
def nm(v):
    if not v.isdigit(): return ''
    n=int(v)
    if n>=B0: return norm(txt(newtlk,n-B0).decode('cp1252','replace'))
    return norm(txt(den,n).decode('cp1252','replace'))
activar={norm(x) for x in json.load(open('activar.json'))}
activar|={'aberrantblood','aberrationbloodbulgingeyes','aberrationbloodflexiblelimbs','aberrationbloodsegmentedeyes','aberrationbloodwindingtail','shieldspecializationlight','shieldspecializationheavy'}
def p8name(j):
    t=T_('p8','feat').rows.get(j) if False else None
P8RAW=T_('p8','feat')
found=set(); hidden=0; shown=0
for j,r in FT.rows.items():
    if j in fsrc or j in fmap.values() or r.get('allclassescanuse')!='1': continue
    raw=P8RAW.rows.get(j,{}); v=raw.get('feat',E)
    name=''
    if v.isdigit(): name=norm(txt(p8t,int(v)-B0).decode('cp1252','replace') if int(v)>=B0 else txt(den,int(v)).decode('cp1252','replace'))
    hit=next((a for a in (name,norm(r.get('label')),norm(r.get('label','').replace('feat_',''))) if a in activar),None)
    if hit: found.add(hit); shown+=1
    else: r['allclassescanuse']='0'; hidden+=1
rep['info'].append('dotes generales nuevas visibles %d, ocultas %d'%(shown,hidden))
rep['activar sin encontrar']=sorted(activar-found-{nm(r.get('feat',E)) for r in FT.rows.values()}-{norm(r.get('label')) for r in FT.rows.values()})

FT.rows[2510]['allclassescanuse']='1'  # Augment Summoning (la pide Beckon the Frozen)
# High Arcana (12/2026): sin accion los modos, nivel minimo y descripcion en espanol con el espacio que cuesta
def _txt(idx,s):
    f_,snd_,ln_,_=newtlk[idx]; newtlk[idx]=(f_|1,snd_,ln_,s.encode('cp1252'))
def _pon(fila,nombre,desc,coste):
    r=FT.rows[fila]
    cuerpo='Tipo de dote: de clase (Archimago)\nCoste: al elegirla perdés de forma permanente un espacio de conjuro arcano de %s.\n\n%s'%(coste,desc)
    if nombre: _txt(int(r['feat'])-B0,nombre)
    _txt(int(r['description'])-B0,cuerpo)
_pon(3005,'Maestría de los elementos','Beneficio: podés cambiar el elemento (ácido, frío, fuego, electricidad o sónico) de tus conjuros arcanos al lanzarlos.','nivel 8')
_pon(3006,'Maestría de formas','Beneficio: tus conjuros de área o efecto (explosión, cono, cilindro, emanación o propagación) pueden dejar huecos que protegen a quien elijas.','nivel 6')
_pon(3012,'Fuego arcano','Beneficio: convertís un conjuro arcano en un rayo de fuego arcano (ataque de toque a distancia) que hace 1d6 por nivel de Archimago más 1d6 por nivel del conjuro. Ignora la resistencia a conjuros.\n\nUso: se activa sin gastar acción; el siguiente conjuro arcano que lances sale al instante como fuego arcano.','nivel 9')
for _f in (3007,3008,3009,3010,3011):
    _pon(_f,None,'Beneficio: tu nivel de lanzador arcano aumenta en 1. Cada vez que se elige cuesta otro espacio.','nivel 5')
_t='Tipo de dote: de clase (Archimago o Hierofante)\n\nArchimago: cuesta de forma permanente un espacio de conjuro arcano de nivel 5. Dos veces por descanso, activala (sin gastar acción) y el siguiente conjuro arcano sale al instante, sin ataques de oportunidad ni contraconjuro y sin gastar su espacio.\n\nHierofante: elegís un conjuro divino que queda como aptitud sortílega.'
_txt(int(FT.rows[2825]['description'])-B0,_t)
_txt(int(FT.rows[2825]['feat'])-B0,'Aptitud sortílega')
for _f in (3012,2825,2826,2827,2828,2829):
    FT.rows[_f]['reqaction']='0'; FT.rows[_f]['targetself']='1'
for _f,_n in ((3012,9),(3005,8),(3006,6),(3007,5),(2825,5)):
    FT.rows[_f]['minspelllvl']=str(_n)
# Tanda de dotes (12/2026)
FT.rows[2807]['allclassescanuse']='0'      # Improved Trip: apagada, vale Derribo mejorado (17)
FT.rows[3594]['allclassescanuse']='0'      # Mother Cyst: no activar
for _f in (2809,5285,5288):
    for _c,_v in list(FT.rows[_f].items()):
        if _c.startswith(('prereqfeat','orreqfeat')) and _v=='2807': FT.rows[_f][_c]='17'
for _c in ('reqskill','reqskill2'):
    if FT.rows[24054].get(_c) in ('7','43'): FT.rows[24054][_c]='47'   # Relic Hunter: Saber (Historia)
for _s in range(2854,2862):                # conjuros necroticos: nadie los aprende
    for _c in ('bard','cleric','druid','paladin','ranger','wiz_sorc'):
        if _c in ST.rows[_s]: ST.rows[_s][_c]=E
_txt(int(FT.rows[5268]['description'])-B0,'Tipo de dote: de clase\n\nBeneficio: +1 a todas las habilidades de Saber.')
_txt(int(FT.rows[24054]['description'])-B0,'Tipo de dote: General\nRequisitos: Tasar 1, Saber (Historia) 1.\n\nBeneficio: +5 a Tasar y a Saber (Historia).')
def _par(fila,nombre,desc):
    r=FT.rows[fila]
    if nombre: _txt(int(r['feat'])-B0,nombre)
    _txt(int(r['description'])-B0,desc)
_par(5202,'Esquiva expeditiva','Tipo de dote: General\n\nBeneficio: si en los últimos 6 segundos te moviste 12 metros o más, ganás +2 de esquiva a la CA durante 6 segundos.')
_par(5277,'Escuela de Xaniqos','Tipo de dote: de estilo\n\nBeneficio: si en los últimos 6 segundos te moviste 3 metros o más, tus virotes de ballesta hacen +1d6 de daño durante 6 segundos.')
_par(5394,'Forma duradera','Tipo de dote: aberrante\n\nBeneficio: al completar un descanso ganás 2 puntos de golpe temporales por cada dote aberrante que tengas.')
_par(24746,'Garra de tierra','Tipo de dote: de reserva\n\nBeneficio: mientras tengas preparado un conjuro de tierra, un enemigo que falle una salvación de Fortaleza reduce su velocidad durante 6 segundos: 5 pies de cada 30 por nivel de ese conjuro (quedan al menos 5 pies). No afecta a quien vuela o nada. Quien supera la salvación queda inmune durante 24 horas.')
_par(24747,'Elevarse','Tipo de dote: de reserva\n\nBeneficio: mientras tengas preparado un conjuro de aire, podés saltar volando. No funciona con armadura o carga pesada, ni donde no se puede volar, saltar o trepar. Ganás +1 al nivel de lanzador con conjuros de aire.')
# Maniobras: sin el Derribar ni el Desarmar de PRC8 (quedan los del juego base)
for _f,_subs in ((3482,['3476','3477','3479','3480']),(3492,['3475','2344'])):
    for _i in range(1,6):
        ST.rows[_f]['subradspell%d'%_i]=_subs[_i-1] if _i<=len(_subs) else E
# Dive For Cover: modo apagable (accion nueva sobre una copia de la fila de Snowflake)
_n=max(ST.rows)+1
ST.rows[_n]=dict(ST.rows[3499])
ST.rows[_n].update({'label':'RDO_DiveForCover','impactscript':'rdo_divecover','featid':'2578','name':FT.rows[2578]['feat'],'spelldesc':FT.rows[2578]['description'],'conjtime':'0','casttime':'0'})
FT.rows[2578].update({'spellid':str(_n),'targetself':'1','reqaction':'0'})
_par(2578,'Cuerpo a tierra','Tipo de dote: General\n\nBeneficio: modo que prendés y apagás. Mientras está activo, al fallar una salvación de Reflejos la repetís, pero caés al suelo.')
_par(2617,'Ilusión deslumbrante','Tipo de dote: General\n\nBeneficio: al lanzar un conjuro de ilusión, los enemigos a 9 metros quedan deslumbrados durante un asalto.')
_par(4489,'Danza del copo de nieve','Tipo de dote: General\n\nBeneficio: gastás un uso de música de bardo y sumás tu modificador de Carisma al ataque con armas cortantes de una mano, tantos asaltos como rangos de Interpretar. Necesitás la otra mano libre, armadura y carga ligeras. Al terminar quedás fatigado 10 minutos.')
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'es_dotes.py'),encoding='utf-8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'disp.py'),encoding='utf-8').read())
emit(FT,'feat'); emit(ST,'spells'); emit(CT,'classes')
# ---------- referencias en otras tablas ----------
def copy_ours(n):
    t=T_('ours',n)
    if t: emit(t,n)
emit(T_('ours','skills'),'skills')
names=sorted({os.path.basename(p)[:-4] for p in glob.glob('p8/*.2da')}|{os.path.basename(p)[:-4] for p in glob.glob('old/*.2da')})
for n in names:
    if n in done or n.startswith(('cls_skill_','cls_feat_','cls_pres_')):
        if n not in done:
            t=T_('ours',n)
            if t is None:
                t=p8tab(n)
                if t and n.startswith('cls_skill_'): remap_tab(t,['skillindex'],sk)
            if t:
                if T_('ours',n): remap_tab(t,['featindex'],fm)
                emit(t,n)
        continue
    t,o,b=p8tab(n),T_('ours',n),oldtab(n)
    for x in (o,b):
        if x: remap_tab(x,['featindex','grantedfeat','castablefeat'],fm)
    if t is None: copy_ours(n); continue
    if n=='iprp_feats' and o:
        mv={}
        for i in range(571,606):
            if not empty(o.rows.get(i)) and not empty(t.rows.get(i)) and norm(o.rows[i].get('label'))!=norm(t.rows[i].get('label')):
                mv[i]=20000+i; assert empty(t.rows.get(20000+i))
                t.rows[20000+i]=t.rows[i]; t.rows[i]={c:o.rows[i].get(c,E) for c in t.low}
        json.dump(mv,open('mapa_iprp.json','w')); rep['info'].append('iprp_feats de PRC8 movidas: %d'%len(mv))
    if o is None: emit(t,n); continue
    merged_cols(t,o)
    if b is None and n not in('ruleset','racialtypes'): 
        for i,r in o.rows.items():
            if empty(t.rows.get(i)): t.rows[i]={c:r.get(c,E) for c in t.low}
        emit(t,n); continue
    for i,r in o.rows.items():
        if n=='iprp_feats' and r.get('featindex',E).isdigit(): r['featindex']=fm(r['featindex'])
        if empty(r) : continue
        tr_=t.rows.get(i); br=b.rows.get(i) if b else None
        if empty(tr_): t.rows[i]={c:r.get(c,E) for c in t.low}
        elif norm(r.get('label'))==norm(tr_.get('label')) or 'label' not in r: t.rows[i]=threeway(r,tr_,br,t.low)
        elif br is None or any(r.get(c,E).lower()!=br.get(c,E).lower() for c in r):
            rep['fila en conflicto, queda la de PRC8 salvo baseitems'].append('%s %d nuestra=%s prc8=%s'%(n,i,r.get('label'),tr_.get('label')))
            if n=='baseitems': t.rows[i]={c:r.get(c,E) for c in t.low}
    emit(t,n)
_i=int(FT.rows[2510]['description'])-B0
f_,snd_,ln_,_=newtlk[_i]; newtlk[_i]=(f_,snd_,ln_,'Tipo de dote: General\nRequisitos: Soltura en Conjuración\n\nBeneficio: cada criatura que convoques con un conjuro de invocación gana +4 a Fuerza y Constitución mientras dure.\n\nUso: automático.'.encode('cp1252'))
wtlk('rdo_v1_prc8.tlk',rdo_head,newtlk)
json.dump(pend,open('pendientes_trad.json','w'),ensure_ascii=False)
json.dump({'feat':fmap,'spells':{k:v for k,v in smap.items() if k!=v}},open('mapa.json','w'))
with open('informe.txt','w') as f:
    for k,v in rep.items():
        f.write('== %s (%d)\n'%(k,len(v))+'\n'.join(v)+'\n')
print('custom',len(CUSTOM));print('tablas',len(done),'tlk',len(rdo),'->',len(newtlk),'sin traducir',len(pend),'dialog es',bool(es))
for k,v in rep.items(): print(k,len(v),v[:6] if k!='info' else v)

# (12/2026) sin la dote PRC Options (2285)
for _p in glob.glob(OUT+'/cls_feat_*.2da'):
    _b=open(_p,'rb').read().split(b'\n')
    _b=[l for l in _b if not (len(l.split())>2 and l.split()[2]==b'2285')]
    open(_p,'wb').write(b'\n'.join(_b))

# (12/2026) las listas de clase de PRC8 ofrecen dotes generales con ALLCLASSESCANUSE=0: quitar las nuevas sin "Activar"
def _nombre(v):
    if not v.isdigit(): return ''
    n=int(v); a,i=(p8t,n-B0) if n>=B0 else (den,n)
    return norm(txt(a,i).decode('cp1252','replace'))
_P8=T_('p8','feat'); _FO=T_('ours','feat')
def _aprobada(f):
    r=FT.rows[f]; lab=r.get('label','')
    return any(a in activar for a in (_nombre(_P8.rows.get(f,{}).get('feat',E)),norm(lab),norm(lab.lower().replace('feat_',''))))
_antes=set()
for a,r in _FO.rows.items():
    if r.get('feat',E)==E: continue
    if a in fmap: _antes.add(fmap[a])
    elif norm(r.get('label'))==norm(FT.rows.get(a,{}).get('label')): _antes.add(a)
def _out(n):
    for p in glob.glob(OUT+'/*.2da'):
        if os.path.basename(p)[:-4].lower()==n.lower(): return Tab(p)
_jug=[c for c in CT.rows.values() if c.get('playerclass')=='1']
_exige=set()
for c in _jug:
    t=_out(c.get('prereqtable',E))
    if t:
        _exige|={int(x['reqparam1']) for x in t.rows.values() if x.get('reqtype') in('FEAT','FEATOR') and x.get('reqparam1',E).isdigit()}
_listas={c.get('featstable',E).lower() for c in _jug}
_en=collections.defaultdict(set)
for n in _listas:
    t=_out(n)
    for r in (t.rows.values() if t else ()):
        if r.get('list') in('0','1') and r.get('featindex',E).isdigit(): _en[int(r['featindex'])].add(n)
_VARIANTE={'0','1','2','4','9','10','11','12','13','15','85','86','87'}   # variantes por arma o habilidad
_GRUPOS={'52','53','54','59','60','63','73','75','76','80','81','82','89','95','96','97','103','114'}
_fuera=set()
for f,r in FT.rows.items():
    if f<1116 or f in _antes or r.get('label',E)==E or r.get('masterfeat') in _VARIANTE or _aprobada(f): continue
    if r.get('allclassescanuse')=='1' or len(_en.get(f,()))>=3 or (r.get('masterfeat') in _GRUPOS and f in _en): _fuera.add(f)
_fuera|={5184,5196,5269,5271,5272,5371,24040,24041,24243,25998}   # propias de una o dos clases, sin "Activar"
# (12/2026) de fabricacion solo quedan Brew Potion, Scribe Scroll, Craft Wand y Craft Staff (decision del responsable)
_fuera|={2920,2925,2926,2927,2929,3004,3488,3489,3490,3491,3528}
_fuera-=set(_ACTIVAS)   # disp.py: activadas a proposito, la limpieza no las apaga
_exigidas=sorted(_fuera&_exige); _fuera-=_exige
_quitadas=0
for p in glob.glob(OUT+'/cls_feat_*.2da'):
    t=Tab(p)
    q=[r for i,r in sorted(t.rows.items()) if not (r.get('list') in('0','1','2') and r.get('featindex',E).isdigit() and int(r['featindex']) in _fuera)]
    if len(q)!=len(t.rows):
        _quitadas+=len(t.rows)-len(q); t.rows=dict(enumerate(q)); t.write(p)
_t=_out('feat')
for r in _t.rows.values():   # Desarme mejorado de PRC8 queda fuera: vale el del juego base (9)
    for c,v in r.items():
        if c.startswith(('prereqfeat','orreqfeat')) and v=='5196': r[c]='9'
for f in _fuera:
    if f in _t.rows: _t.rows[f]['allclassescanuse']='0'
_t.write(OUT+'/feat.2da')
# (12/2026) el grupo de competencias exoticas propias (masterfeats 112) choca con Focused Lexicon de PRC8: pasa a una fila nueva
_M=_out('masterfeats'); _mo=T_('ours','masterfeats').rows[112]; _mn=max(_M.rows)+1
_M.rows[_mn]={c:_mo.get(c,E) for c in _M.low}; _M.write(OUT+'/masterfeats.2da')
_F=_out('feat')
for _r in _F.rows.values():
    if _r.get('label','').startswith('WeaponProficiencyExotic_') and _r.get('masterfeat') in('112','138'): _r['masterfeat']=str(_mn)   # 138 no existe (latigo, hacha enana)
_F.write(OUT+'/feat.2da')
print('filtro: dotes fuera',len(_fuera),'filas quitadas',_quitadas)
print('exigidas por una clase (quedan):',[(f,FT.rows[f]['label']) for f in _exigidas])
json.dump(sorted(_fuera),open('fuera.json','w'))

# (12/2026) "lo que no tiene Activar no entra": conjuros nuevos, dominios nuevos y restos de sistemas no traidos
_QUITAR={2360,38,1089,2919,4235,3263,3264,3265,3266,5323,25999}|set(range(4469,4485))|set(range(7700,7730))
for p in glob.glob(OUT+'/cls_feat_*.2da'):
    t=Tab(p)
    q=[r for i,r in sorted(t.rows.items()) if not (r.get('featindex',E).isdigit() and int(r['featindex']) in _QUITAR)]
    if len(q)!=len(t.rows): t.rows=dict(enumerate(q)); t.write(p)
_t=_out('feat')
for f in _QUITAR:
    if f in _t.rows: _t.rows[f]['allclassescanuse']='0'
_t.write(OUT+'/feat.2da')
_C=('bard','cleric','druid','paladin','ranger','wiz_sorc')
_tenia=collections.defaultdict(set)
for i,o in SO.rows.items():
    for c in _C:
        if o.get(c,E)!=E: _tenia[smap.get(i,i)].add(c)
_s=_out('spells'); _n=0
for i,r in _s.rows.items():
    for c in _C:
        if r.get(c,E)!=E and c not in _tenia.get(i,()): r[c]=E; _n+=1
_s.write(OUT+'/spells.2da')
_BASE={'cls_spell_bard':'bard','cls_spcr_bard':'bard','cls_spell_sorc':'wiz_sorc','cls_spcr_sorc':'wiz_sorc','cls_spell_cler':'cleric'}
_m=0
for p in glob.glob(OUT+'/cls_spell_*.2da')+glob.glob(OUT+'/cls_spcr_*.2da'):
    t=Tab(p); col=_BASE.get(os.path.basename(p)[:-4].lower()); ch=False
    for r in t.rows.values():
        v=r.get('realspellid',r.get('spellid',E))
        if r.get('level',E)!=E and v.isdigit() and (int(v) not in _tenia or (col and col not in _tenia[int(v)])):
            r['level']=E; ch=True; _m+=1
    if ch: t.write(p)
_d=_out('domains'); _od=T_('ours','domains')
for i,r in _d.rows.items():
    o=_od.rows.get(i)
    if o is None or o.get('label',E)==E:
        for c in r: r[c]=E
    else:
        for k in range(1,10): r['level_%d'%k]=sm(o.get('level_%d'%k,E))
_d.write(OUT+'/domains.2da')
_k=_out('classes')   # Agente arpista: la nuestra, sin conjuros
for c in ('spellcaster','spellgaintable','spellknowntable','spelltablecolumn','epiclevel'):
    _k.rows[28][c]=T_('ours','classes').rows[28].get(c,E)
_k.write(OUT+'/classes.2da')
print('sin Activar: celdas de conjuro',_n,'entradas en libros',_m)
_z=_out('racialtypes')   # (12/2026) al crear personaje solo las 7 razas del juego base
for i,r in _z.rows.items():
    if i>6 and r.get('playerrace')=='1': r['playerrace']='0'
_z.write(OUT+'/racialtypes.2da')
# (12/2026) posiciones donde el TLK anterior tenia texto propio encima de un texto de PRC8: se agregan al final
_ARR={
 70202:'Trepar',
 70203:'Característica: Fuerza.\nRequiere entrenamiento: no.\nClases: muchas.\n\nPodés trepar acantilados y otros obstáculos. La CD de la mayoría de las paredes es 25.\n\nUso: automático.',
 70204:'Convocar muertos vivientes I',
 47209:'Golpe marcial santificado (látigo)',
 47210:'Golpe marcial santificado (tridente)',
 47211:'Golpe marcial vil (látigo)',
 47212:'Golpe marcial vil (tridente)',
 47940:'Shugenja épico',
 47942:'Foco elemental',
 47155:'Forma arquetípica',
 12358:'Tipo de dote: de clase.\nRequisitos: espía ninja de nivel 7.\n\nBeneficio: podés quitarte el disfraz y volver al instante a tu aspecto normal.\n\nUso: se activa.',
}
_nuevo={}
for _k,_s in _ARR.items():
    _f,_sn,_ln,_=p8t[_k]; _nuevo[str(B0+_k)]=str(B0+len(newtlk)); newtlk.append((_f|1,_sn,_ln,_s.encode('cp1252')))
for _p in glob.glob(OUT+'/*.2da'):
    _n=os.path.basename(_p)[:-4]; _src=T_('p8',_n)
    if not _src: continue
    _t=Tab(_p); _ch=False
    for _i,_r in _t.rows.items():
        _o=_src.rows.get(_i)
        if not _o: continue
        for _c,_v in _r.items():
            if _c in STRCOLS and _v in _nuevo and _o.get(_c)==_v: _r[_c]=_nuevo[_v]; _ch=True
    if _ch: _t.write(_p)
wtlk('rdo_v1_prc8.tlk',rdo_head,newtlk)
print('tlk: textos corregidos',len(_ARR))
# (12/2026) competencias por arma (se agregan): las exoticas que el modulo ya tiene (27003+) quedan solo con la nuestra
_WP={
 7901:'Espada corta',
 7902:'Espada larga',
 7903:'Hacha de batalla',
 7905:'Mangual ligero',
 7906:'Martillo de guerra',
 7907:'Arco largo',
 7908:'Maza ligera',
 7909:'Alabarda',
 7910:'Arco corto',
 7912:'Espadón',
 7913:'Gran hacha',
 7914:'Dardo',
 7917:'Mangual pesado',
 7918:'Martillo ligero',
 7919:'Hacha de mano',
 7923:'Lucero del alba',
 7924:'Estoque',
 7925:'Cimitarra',
 7927:'Lanza',
 7929:'Hoz',
 7930:'Honda',
 7931:'Hacha arrojadiza',
 7932:'Tridente',
 7935:'Hoja élfica ligera',
 7936:'Hoja élfica fina',
 7937:'Hoja élfica de corte',
 7938:'Lanza ligera',
 7939:'Pico pesado',
 7940:'Pico ligero',
 7941:'Sai',
 7942:'Nunchaku',
 7943:'Cimitarra pesada (falchion)',
 7944:'Cachiporra',
 7945:'Katar',
 7946:'Maza pesada',
 7947:'Mazo',
 7948:'Cimitarra doble',
 7949:'Aguijada',
 7950:'Garra de águila',
 7951:'Ballesta ligera',
 7952:'Ballesta pesada',
 7953:'Bastón',
 7954:'Daga',
 7955:'Clava'}
_F=_out('feat'); _tr={}
def _nuevo(t):
    newtlk.append((1,newtlk[0][1],0.0,t.encode('cp1252'))); return str(B0+len(newtlk)-1)
for _i,_n in _WP.items():
    _r=_F.rows[_i]; _r['allclassescanuse']='1'
    _r['feat']=_nuevo('Competencia con arma (%s)'%_n)
    _r['description']=_nuevo('Tipo de dote: competencia\n\nBeneficio: sos competente con %s, sin penalizador al ataque.\n\nUso: autom\u00e1tico.'%_n.lower())
_F.write(OUT+'/feat.2da')
wtlk('rdo_v1_prc8.tlk',rdo_head,newtlk)
print('competencias por arma',len(_WP))

# (12/2026) Archimago: Maestria del contraconjuro (arcano superior) y descripciones que faltaban de Volar y Doblar a muerto
_F=_out('feat'); _r=dict(_F.rows[3006])
_r['label']='FEAT_MASTERY_COUNTERSPELL'; _r['constant']='FEAT_MASTERY_COUNTERSPELL'; _r['minspelllvl']='7'
_r['feat']=_nuevo('Maestría del contraconjuro')
_r['description']=_nuevo('Tipo de dote: de clase (Archimago)\nRequisitos: lanzar conjuros arcanos de nivel 7\nCoste: al elegirla perdés de forma permanente un espacio de conjuro arcano de nivel 7.\n\nBeneficio: cuando contrarrestás un conjuro, lo devolvés. Si es ofensivo se lanza contra quien lo intentó; si es de ayuda, sobre vos. Usa tu nivel de lanzador y respeta tu Maestría de formas y de los elementos. No gasta más espacios que el contraconjuro.\n\nUso: automático.')
_F.rows[27151]=_r; _F.write(OUT+'/feat.2da')
_C=_out('cls_feat_arch'); _n=max(_C.rows)+1
_c=dict(_C.rows[2]); _c['featlabel']='FEAT_MASTERY_COUNTERSPELL'; _c['featindex']='27151'
_C.rows[_n]=_c; _C.write(OUT+'/cls_feat_arch.2da')
_S=_out('spells')
_S.rows[19598]['spelldesc']=_nuevo('Escuela: transmutación.\nComponentes: verbal y somático.\nAlcance: toque.\nDuración: 1 asalto por nivel de lanzador.\n\nLa criatura tocada gana 33% de velocidad de movimiento y queda flotando. Mientras dure, con la dote Volar puede elevarse o posarse (usándola sobre sí misma) y volar hasta un punto (usándola sobre el terreno).')
_S.rows[2086]['spelldesc']=_S.rows[1568]['spelldesc']; _S.write(OUT+'/spells.2da')
# (12/2026) la descripcion del Archimago no nombraba el contraconjuro y pedia "Lore", que aca es Saber (Arcano)
_i=int(_out('classes').rows[100]['description'])-B0
_f,_sn,_ln,_t=newtlk[_i]; _t=_t.decode('cp1252')
_t=_t.replace('Lore 15 ranks','Knowledge (Arcana) 15 ranks').replace('* Mastery of Elements:','* Mastery of Counterspelling: When the Archmage counterspells a spell, it is turned back: hostile spells hit the original caster, helpful ones the Archmage. Requires 7th-level arcane spells and permanently costs one 7th-level slot.\n* Mastery of Elements:')
newtlk[_i]=(_f,_sn,_ln,_t.encode('cp1252'))
# (12/2026) Requisitos de las descripciones de clase: lo que de verdad piden las tablas.
_REQ=[
 (90506,'Feats: Cleave, Endurance, Power Attack','Feats: Cleave, Toughness (Dureza), Power Attack'),
 (90506,'Skills: Intimidate (8 ranks), Lore (2 ranks), Perform (2 ranks)','Skills: Intimidar (8 ranks)'),
 (90534,'Concentration (4 ranks), Spellcraft (8 ranks), Lore (8 ranks), Persuade (2 ranks).','Concentración (4 ranks), Conocimiento de Conjuros (8 ranks), Saber (Arcano) (8 ranks), Diplomacia (2 ranks).'),
 (90535,'Skills: Lore (6 ranks).','Skills: Saber (Arcano) (6 ranks).'),
 (90536,'Skills: Lore (8 ranks).','Skills: Saber (Los Planos) (6 ranks).'),
 (90572,'Base Attack Bonus: +8\nSkills: Lore 10 or more ranks','Skills: Saber (Los Planos) (5 ranks)'),
 (90614,'Skills: Lore 7 ranks.','Skills: Saber (Naturaleza) (4 ranks).'),
 (90688,'Feats: Dirty Fighting, Power Attack, Cleave.\nIntimidate: 3 Ranks.\nLore: 7 Ranks.','Feats: Power Attack, Cleave.\nSkills: Intimidar (3 ranks), Saber (Religión) (3 ranks), Supervivencia (4 ranks).'),
 (90689,'Skills: Craft Weapon 5 ranks, Intimidate 5 ranks, Sense Motive 2 ranks.\nFeats: Iron Will\nSpecial: Must have one Rashemi Berserker Lodge feat (Ettercap, Great Stag, Ice Troll, Owlbear, Snow Tiger, or Wolf Berserker)','Skills: Fabricar Arma (5 ranks), Intimidar (3 ranks), Saber (Historia) (2 ranks), Concentración (2 ranks).\nFeats: Iron Will, Toughness (Dureza), Knockdown (Derribo).\nClass: Barbarian.'),
 (90727,'Skills: Lore 4 ranks, Disable Trap 7, Open Lock 7.','Skills: Saber (Arcano) (4 ranks), Inutilizar Mecanismo (7 ranks), Escapismo (7 ranks), Descifrar Escrituras (7 ranks).'),
 (90762,'Skills: Ride 5 ranks, Heal 5 ranks.\nFeats: Mounted Combat, Mounted Archery','Skills: Cabalgar (5 ranks), Trato con Animales (5 ranks).'),
 (90763,'Skills: Concentration 10 ranks, Spellcraft 10 ranks.','Skills: Concentración (5 ranks), Conocimiento de Conjuros (5 ranks), Saber (Religión) (5 ranks).\nFeats: Spell Focus (Conjuration).\nWill save: +5 or higher.'),
 (90507,'Skills: Lore (6 ranks), Concentration (6 ranks), Spellcraft (6 ranks).','Skills: Saber (Arcano) (6 ranks), Saber (Religión) (6 ranks).'),
 (90772,'5 Ride','5 Cabalgar'),
]
for _k,_a,_z in _REQ:
    _f,_sn,_ln,_t=newtlk[_k]; _s=_t.decode('cp1252').replace('\r\n','\n')
    if _a in _s: newtlk[_k]=(_f,_sn,_ln,_s.replace(_a,_z).encode('cp1252'))
    else: print('requisitos: no encontrado',_k,_a[:40])

# (12/2026) Volar dura 1 minuto por nivel (sp_fly).
for _k,(_f,_sn,_ln,_t) in enumerate(newtlk):
    if b'La criatura tocada gana 33% de velocidad' in _t: newtlk[_k]=(_f,_sn,_ln,_t.replace('1 asalto por nivel de lanzador'.encode('cp1252'),b'1 minuto por nivel de lanzador'))
wtlk('rdo_v1_prc8.tlk',rdo_head,newtlk)
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'ajustes.py'),encoding='utf-8').read())

# (12/2026) el hak viejo daba dos dotes propias (sin efecto) por nivel de clase; al mezclar quedaron como Ataque
# poderoso (28) y mejorado (19) reales y gratis. Se quitan esas concesiones automaticas (List 3).
_q=[]
for p in glob.glob(OUT+'/cls_feat_*.2da'):
    t=Tab(p)
    q=[r for i,r in sorted(t.rows.items()) if not (r.get('featlabel','').startswith('FEAT_NEW_') and r.get('featindex') in('19','28') and r.get('list')=='3')]
    if len(q)!=len(t.rows):
        _q.append((os.path.basename(p)[9:-4],len(t.rows)-len(q))); t.rows=dict(enumerate(q)); t.write(p)
print('ataque poderoso gratis, quitado de',sorted(_q))

# (12/2026) Volar (27133) no se da por nivel: la otorga el script al tener alas o el conjuro Volar. Figura en las clases base solo para el radial.
# Montar (27134) se da a nivel 1 en todas las clases base.
_BASES=('barb','bard','cler','druid','fight','monk','pal','rang','rog','sorc','swash','wiz')
for p in glob.glob(OUT+'/cls_feat_*.2da'):
    t=Tab(p); n=os.path.basename(p)[9:-4].lower()
    q=[r for i,r in sorted(t.rows.items()) if r.get('featindex') not in('27133','27134')]
    nuevo=n in _BASES
    if len(q)==len(t.rows) and not nuevo: continue
    if nuevo:
        f=dict.fromkeys(t.low,'****')
        f.update(featlabel='FEAT_RIDE',featindex='27134',list='3',grantedonlevel='1',onmenu='1'); q.insert(0,f)
        # El radial del cliente solo lista dotes que figuran en la tabla de la clase con OnMenu 1. Nivel 99 = no se otorga sola.
        # Van primeras: el juego descarta filas del final por cada dote sin nombre que haya en la tabla.
        f=dict(f); f.update(featlabel='FEAT_FLY',featindex='27133',grantedonlevel='99'); q.insert(0,f)
    t.rows=dict(enumerate(q)); t.write(p)

# (12/2026) Orc Warlord: pide Cabalgar 5, como dice su texto (la tabla de PRC pide Provocar).
t=Tab(OUT+'/cls_pres_orcwar.2da')
for r in t.rows.values():
    if r.get('reqtype')=='SKILL' and r.get('reqparam1')=='18': r['label']='Ride'; r['reqparam1']='36'
t.write(OUT+'/cls_pres_orcwar.2da')

# (12/2026) Estilos de combate variados (2892, ACP): los estilos se cambian desde el menu de oficios; ninguna clase la da.
_q=[]
for p in glob.glob(OUT+'/cls_feat_*.2da'):
    t=Tab(p)
    q=[r for i,r in sorted(t.rows.items()) if r.get('featindex')!='2892']
    if len(q)!=len(t.rows): _q.append(p); t.rows=dict(enumerate(q)); t.write(p)
print('estilos variados: tablas cambiadas',len(_q))

# (12/2026) Dotes marcadoras de clase (lista 2: "que clase lanzadora avanza", etc.): prc_enforce_mark las exige al
# ganar el nivel y lo quita si faltan. Varias tablas propias de dotes adicionales no daban ese hueco (Spellsword, etc.):
# en esos niveles se usa al menos la cantidad del PRC.
_cl=Tab(OUT+'/classes.2da'); _n=0
def _tabla(nombre,*dirs):
    for d in dirs:
        for f in glob.glob(d+'/*.2da'):
            if os.path.basename(f).lower()==nombre+'.2da': return Tab(f),f
    return None,None
for i,r in sorted(_cl.rows.items()):
    if r.get('playerclass')!='1': continue
    ft,_=_tabla(r.get('featstable',E).lower(),OUT,'p8')
    bt,bp=_tabla(r.get('bonusfeatstable',E).lower(),OUT)
    pt=p8tab(r.get('bonusfeatstable',E).lower())
    if not (ft and bt and pt): continue
    lv={int(x['grantedonlevel']) for x in ft.rows.values() if x.get('list')=='2' and x.get('grantedonlevel','').isdigit()}
    cambia=False
    for l in sorted(lv):
        a,b=bt.rows.get(l-1),pt.rows.get(l-1)
        if a and b and b.get('bonus','').isdigit() and int(b['bonus'])>int(a['bonus'] if a.get('bonus','').isdigit() else 0):
            a['bonus']=b['bonus']; cambia=True
    if cambia: bt.write(bp); _n+=1
print('huecos de dotes marcadoras: tablas corregidas',_n)

# (12/2026) Los jugadores a la velocidad del juego base (PRC8 la baja a 1.75/3.50 y todo se sentia lento).
_cs=Tab(OUT+'/creaturespeed.2da')
_cs.rows[0]['walkrate']='2.00'; _cs.rows[0]['runrate']='4.00'
_cs.write(OUT+'/creaturespeed.2da')

# (12/2026) Con la competencia exotica propia (27003+) alcanza para foco, critico, etc.: PRC8 pide ademas
# (OrReqFeat) la exotica general o la suya, que el semiorco del hacha doble no tiene. Se suma la propia a la lista "o".
_F=_out('feat'); _n=0
for _i,_r in _F.rows.items():
    _p=_r.get('prereqfeat1','****')
    if not (_p.isdigit() and _F.rows.get(int(_p),{}).get('label','').startswith('WeaponProficiencyExotic_')): continue
    _o=[_r.get('orreqfeat%d'%k,'****') for k in range(5)]
    if all(x=='****' for x in _o) or _p in _o or '45' in _o or '****' not in _o: continue
    _r['orreqfeat%d'%_o.index('****')]=_p; _n+=1
_F.write(OUT+'/feat.2da')
print('dotes de armas exoticas propias sin requisito extra',_n)

# (12/2026) Buscar huellas (ver huellas.py)
import importlib.util as _iu
_sp=_iu.spec_from_file_location('huellas',os.path.join(os.path.dirname(os.path.abspath(__file__)),'huellas.py'))
_hue=_iu.module_from_spec(_sp); _sp.loader.exec_module(_hue)
_t,(_r1,_r2)=_hue.tlk(open('rdo_v1_prc8.tlk','rb').read(),[_hue.NOMBRE,_hue.TEXTO]); open('rdo_v1_prc8.tlk','wb').write(_t)
for _n,_f in _hue.cambios(_r1,_r2).items():
    _b=open(OUT+'/'+_n+'.2da','rb').read(); open(OUT+'/'+_n+'.2da','wb').write(_f(_b))

# (12/2026) Propiedad "Arma inteligente" (ver arma_intel.py)
import importlib.util as _iu
_ai_s=_iu.spec_from_file_location('arma_intel',os.path.join(os.path.dirname(os.path.abspath(__file__)),'arma_intel.py'))
_ai=_iu.module_from_spec(_ai_s); _ai_s.loader.exec_module(_ai)
_t,_r=_ai.hue.tlk(open('rdo_v1_prc8.tlk','rb').read(),_ai.TEXTOS+[_ai.TEXTO_INICIATIVA]); open('rdo_v1_prc8.tlk','wb').write(_t)
for _n,_f in (('itempropdef',_ai.itempropdef),('itemprops',_ai.itemprops)):
    _b=open(OUT+'/'+_n+'.2da','rb').read(); open(OUT+'/'+_n+'.2da','wb').write(_f(_b,_r))
open(OUT+'/'+_ai.SUBTIPOS+'.2da','wb').write(_ai.subtipos(_r))
_b=open(OUT+'/feat.2da','rb').read(); open(OUT+'/feat.2da','wb').write(_ai.iniciativa(_b,_r[5]))
