"""Icône de l’application et informations produit. Source de ressources COFF pour Clang."""
import struct
from pathlib import Path
import subprocess
import tempfile
def align(b):return b+b'\0'*(-len(b)%4)
def w(s):return (s+'\0').encode('utf-16-le')
def ver(name,value=b'',children=(),text=False):
    key=align(b'\0'*6+w(name))[6:]
    items=align(value)+b''.join(align(x) for x in children)
    return struct.pack('<3H',6+len(key)+len(items),len(value)//(2 if text else 1),int(text))+key+items
props={'ProductName':'Raccord','FileDescription':'Raccord · Liens des médias','FileVersion':'1.4.0.13','ProductVersion':'1.4.0 beta','InternalName':'Raccord','OriginalFilename':'Raccord.exe'}
info=ver('StringFileInfo',children=[ver('040C04B0',children=[ver(k,w(v),text=True) for k,v in props.items()],text=True)],text=True)
var=ver('VarFileInfo',children=[ver('Translation',struct.pack('<HH',1036,1200))],text=True)
fixed=struct.pack('<13I',0xFEEF04BD,0x10000,0x10004,0x0000D,0x10004,0x0000D,0x3f,2,0x40004,1,0,0,0)
version=ver('VS_VERSION_INFO',fixed,[info,var])
icon=Path('raccord.png').read_bytes()
assert struct.unpack('>II',icon[16:24])==(128,128)
group=struct.pack('<HHHBBBBHHIH',0,1,1,128,128,0,0,1,32,len(icon),1)
manifest=b'''<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<assembly xmlns="urn:schemas-microsoft-com:asm.v1" manifestVersion="1.0">
<assemblyIdentity name="Raccord.Local" type="win32" version="1.4.0.13" processorArchitecture="*"/>
<trustInfo xmlns="urn:schemas-microsoft-com:asm.v3"><security><requestedPrivileges><requestedExecutionLevel level="asInvoker" uiAccess="false"/></requestedPrivileges></security></trustInfo>
</assembly>'''
items={3:icon,14:group,16:version,24:manifest}
buf=bytearray()
def directory(entries):
    buf.extend(struct.pack('<IIHHHH',0,0,0,0,0,len(entries)))
    for k,v in entries:buf.extend(struct.pack('<II',k,v))
base=16+len(items)*8
directory([(k,0x80000000+base+48*n) for n,k in enumerate(items)])
for n,k in enumerate(items):
    directory([(1,0x80000000+len(buf)+24)])
    directory([(1036,base+48*len(items)+16*n)])
def values(b):
    return ''.join('.byte '+','.join(map(str,b[i:i+32]))+'\n' for i in range(0,len(b),32))
asm='.section .rsrc,"dr"\nLbase:\n'+values(buf)
cursor=len(buf)+16*len(items)
for k,b in items.items():
    asm+=f'.rva Lbase+{cursor}\n.long {len(b)},0,0\n'
    cursor+=len(align(b))
for k,b in items.items():asm+=f'L_resource_{k}:\n'+values(align(b))
with tempfile.TemporaryDirectory(dir=Path('.')) as folder:
    f=Path(folder)/'ressources.s'
    f.write_text(asm,encoding='ascii')
    for machine,arch in [('x86_64','amd64'),('aarch64','arm64')]:
        subprocess.run(['clang','-target',machine+'-pc-windows-msvc','-c',str(f),'-o','icone_windows_'+arch+'.syso'],check=True)
