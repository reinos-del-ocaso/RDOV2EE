"""Lector/escritor generico de GFF binario (.git, .are, .utc...) para editar areas desde Python sin herramientas externas.
Uso: exec(open("gff_rw.py").read()); raiz,tipo,ver = parse(bytes); bytes_nuevos = write(raiz,tipo,ver).
Cada struct S tiene .id y .fields = [[etiqueta, tipo, valor]] (tipo 14 = struct anidado, 15 = lista de S). El orden interno cambia al escribir pero el contenido es identico
(comprobado con todos los .git). Para agregar una criatura/placeable a un area: copiar con copy.deepcopy una existente, mover XPosition/YPosition (X/Y en placeables) y append a
"Creature List" / "Placeable List".
"""
import struct
class S:  # struct
    def __init__(s,tid,fields): s.id=tid; s.fields=fields  # list of [label,type,value]
def parse(data):
    hdr=struct.unpack_from('<4s4s12I',data,0)
    so,sc,fo,fc,lo,lc,fdo,fds,fio,fis,lio,lis=hdr[2:]
    labels=[data[lo+16*i:lo+16*i+16].split(b'\0')[0].decode('latin1') for i in range(lc)]
    def rstruct(i,depth=0):
        t,off,n=struct.unpack_from('<3I',data,so+12*i)
        if n==1: idxs=[off]
        elif n==0: idxs=[]
        else: idxs=list(struct.unpack_from('<%dI'%n,data,fio+off))
        fs=[]
        for c in idxs:
            ty,lab,v=struct.unpack_from('<3I',data,fo+12*c)
            raw=data[fo+12*c+8:fo+12*c+12]; fd=fdo+v
            if ty in (0,1): val=raw[0]
            elif ty==2: val=struct.unpack('<H',raw[:2])[0]
            elif ty==3: val=struct.unpack('<h',raw[:2])[0]
            elif ty==4: val=struct.unpack('<I',raw)[0]
            elif ty==5: val=struct.unpack('<i',raw)[0]
            elif ty==6: val=data[fd:fd+8]
            elif ty==7: val=data[fd:fd+8]
            elif ty==8: val=struct.unpack('<f',raw)[0]
            elif ty==9: val=data[fd:fd+8]
            elif ty==10:
                n2=struct.unpack_from('<I',data,fd)[0]; val=data[fd+4:fd+4+n2]
            elif ty==11:
                n2=data[fd]; val=data[fd+1:fd+1+n2]
            elif ty==12:
                tl,sref,cnt=struct.unpack_from('<3I',data,fd); p=fd+12; subs=[]
                for _ in range(cnt):
                    lid,ln=struct.unpack_from('<2I',data,p); subs.append((lid,data[p+8:p+8+ln])); p+=8+ln
                val=(sref,subs)
            elif ty==13:
                n2=struct.unpack_from('<I',data,fd)[0]; val=data[fd+4:fd+4+n2]
            elif ty==14: val=rstruct(v)
            elif ty==15:
                p=lio+v; n2=struct.unpack_from('<I',data,p)[0]
                val=[rstruct(x) for x in struct.unpack_from('<%dI'%n2,data,p+4)] if n2 else []
            else: raise ValueError(ty)
            fs.append([labels[lab],ty,val])
        return S(t,fs)
    return rstruct(0), hdr[0], hdr[1]
def write(root,ftype,fver):
    structs=[];fields=[];labels=[];fdata=bytearray();fidx=[];lists=bytearray()
    lab={}
    def L(x):
        if x not in lab: lab[x]=len(labels); labels.append(x)
        return lab[x]
    def wstruct(st):
        i=len(structs); structs.append(None)
        idxs=[]
        for label,ty,val in st.fields:
            fi=len(fields); fields.append(None); idxs.append(fi)
            if ty in (0,1): d=bytes([val])+b'\0\0\0'
            elif ty==2: d=struct.pack('<H',val)+b'\0\0'
            elif ty==3: d=struct.pack('<h',val)+b'\0\0'
            elif ty==4: d=struct.pack('<I',val)
            elif ty==5: d=struct.pack('<i',val)
            elif ty==8: d=struct.pack('<f',val)
            elif ty in (6,7,9,10,11,12,13):
                off=len(fdata)
                if ty in (6,7,9): fdata.extend(val)
                elif ty==10: fdata.extend(struct.pack('<I',len(val))+val)
                elif ty==11: fdata.extend(bytes([len(val)])+val)
                elif ty==12:
                    sref,subs=val; body=b''.join(struct.pack('<2I',a,len(b))+b for a,b in subs)
                    fdata.extend(struct.pack('<3I',len(body)+8,sref,len(subs))[0:0]+struct.pack('<I',4+4+len(body))[0:0])
                    # CExoLocString: total size(after this field), strref, count, substrings
                    fdata.extend(struct.pack('<3I',4+4+len(body),sref,len(subs))+body)
                elif ty==13: fdata.extend(struct.pack('<I',len(val))+val)
                d=struct.pack('<I',off)
            elif ty==14:
                d=struct.pack('<I',wstruct(val))
            elif ty==15:
                sub=[wstruct(x) for x in val]; off=len(lists)
                lists.extend(struct.pack('<I',len(sub))+b''.join(struct.pack('<I',x) for x in sub)); d=struct.pack('<I',off)
            fields[fi]=struct.pack('<3I',ty,L(label),0)[:8]+d
        if len(idxs)==1: structs[i]=struct.pack('<3I',st.id,idxs[0],1)
        elif not idxs: structs[i]=struct.pack('<3I',st.id,0xFFFFFFFF,0)
        else:
            off=len(fidx)*4; fidx.extend(idxs)
            structs[i]=struct.pack('<3I',st.id,off,len(idxs))
        return i
    wstruct(root)
    so=56; sb=b''.join(structs); fo=so+len(sb); fb=b''.join(fields); lo=fo+len(fb)
    lb=b''.join(x.encode('latin1').ljust(16,b'\0') for x in labels); fdo=lo+len(lb)
    fio=fdo+len(fdata); fib=b''.join(struct.pack('<I',x) for x in fidx); lio=fio+len(fib)
    hdr=struct.pack('<4s4s12I',ftype,fver,so,len(structs),fo,len(fields),lo,len(labels),fdo,len(fdata),fio,len(fib),lio,len(lists))
    return hdr+sb+fb+lb+bytes(fdata)+fib+bytes(lists)
