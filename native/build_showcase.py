"""Repackage the verified Windows 4.4.1 runtime and existing 4.4 imports.
New models are parsed at runtime from GLB to avoid cross-version import binaries.
"""
from pathlib import Path
import struct, hashlib, subprocess, sys
root=Path(__file__).resolve().parent
# V28 builds on the exact prior standalone package, retaining all its licensed
# assets and imported resources. Pass the prior EXE as the first argument.
old=Path(sys.argv[1]) if len(sys.argv)>1 else root.parent/'dist'/'Khuleg-Hyper-V25.exe'
out=root.parent/'dist'/'Khuleg-Living-V28.exe'
pack=root.parent/'dist'/'Khuleg-Living-V28.pck'
out.parent.mkdir(parents=True,exist_ok=True)
def align(n):return (n+15)&~15
with old.open('rb') as f:
 f.seek(-12,2);length=struct.unpack('<Q',f.read(8))[0];assert f.read(4)==b'GDPC'
 start=f.seek(-12-length,2);header=f.read(100);base=struct.unpack_from('<Q',header,24)[0];cnt=struct.unpack_from('<I',header,96)[0]
 entries={}
 for _ in range(cnt):
  n=struct.unpack('<I',f.read(4))[0];name=f.read(n).rstrip(b'\0').decode();offset,size=struct.unpack('<QQ',f.read(16));digest=f.read(16);flags=struct.unpack('<I',f.read(4))[0];entries[name]=(offset,size,digest,flags)
 data={}
 for name,(offset,size,digest,flags) in entries.items():
  if name.endswith(('.gd.remap','.gdc')) or name=='main.tscn.remap' or name.startswith('.godot/exported/'):continue
  f.seek(start+base+offset);blob=f.read(size);assert hashlib.md5(blob).digest()==digest,name;data[name]=blob
 f.seek(0);exe=bytearray(f.read(start))
for name in ['race.gd','stable_profile.gd','stable_showroom.gd','presentation.gd','open_steppe.gd','horse.gd','horse_coat.gdshader','ride_surface.gd','steppe_hud.gd','sky.gdshader','terrain_native.gd','mount_physics.gd','living_world.gd','cascade.gdshader','startup_screen.gd','flag_cloth.gdshader','title_flag.gdshader','open_steppe.gdshader','addons/terrain_3d/terrain.gdextension','addons/terrain_3d/LICENSE.txt']:
 data[name]=(root/name).read_bytes()
if not (root/'assets/v25/khustai_dem.f32').exists():
 subprocess.run([sys.executable,str(root/'download_v25_dem.py')],check=True)
for path in (root/'assets/v25').glob('khustai_dem.*'):
 data['assets/v25/'+path.name]=path.read_bytes()
for key,lat,lon in [('orkhon',46.785,101.962),('khuvsgul',50.47,100.16),('gobi',43.76,102.25),('khentii',47.99,107.45),('altai',48.50,88.10),('khui',47.88,106.48)]:
 if not (root/'assets/v28'/f'{key}_dem.f32').exists():
  subprocess.run([sys.executable,str(root/'download_v28_dem.py'),key,str(lat),str(lon)],check=True)
for path in (root/'assets/v28').glob('*_dem.*'):
 data['assets/v28/'+path.name]=path.read_bytes()
for name in ['studio_splash.jpg','studio_boot.png','title_screen.jpg','mongolia_flag.svg']:
 data['assets/v28/'+name]=(root/'assets/v28'/name).read_bytes()
# Exported Godot project.binary is ECFG: length-prefixed name and Variant bytes.
# Set the official engine boot splash before the first script/UI frame.
project=data['project.binary']
assert project[:4]==b'ECFG'
n=struct.unpack_from('<I',project,4)[0];pos=8;props={}
for _ in range(n):
 klen=struct.unpack_from('<I',project,pos)[0];pos+=4
 k=project[pos:pos+klen];pos+=klen
 vlen=struct.unpack_from('<I',project,pos)[0];pos+=4
 props[k]=project[pos:pos+vlen];pos+=vlen
assert pos==len(project)
def variant_string(value):
 raw=value.encode('utf8')
 return struct.pack('<II',4,len(raw))+raw+b'\0'*((-len(raw))%4)
props[b'application/boot_splash/image']=variant_string('res://assets/v28/studio_boot.png')
props[b'application/boot_splash/show_image']=struct.pack('<II',1,1)
props[b'application/boot_splash/fullsize']=struct.pack('<II',1,1)
props[b'application/boot_splash/bg_color']=struct.pack('<Iffff',20,0,0,0,1)
data['project.binary']=b'ECFG'+struct.pack('<I',len(props))+b''.join(struct.pack('<I',len(k))+k+struct.pack('<I',len(v))+v for k,v in props.items())
# Build format-v2 directory, relative file offsets and per-file digests.
directory=bytearray();payload=bytearray()
for name,blob in sorted(data.items()):
 b=name.encode();b+=b'\0'*((-len(b))%4)
 offset=len(payload);payload+=blob;payload+=b'\0'*(align(len(payload))-len(payload))
 directory+=struct.pack('<I',len(b))+b+struct.pack('<QQ',offset,len(blob))+hashlib.md5(blob).digest()+struct.pack('<I',0)
base=align(100+len(directory))
h=bytearray(header);struct.pack_into('<Q',h,24,base);struct.pack_into('<I',h,96,len(data))
pck=h+directory+b'\0'*(base-100-len(directory))+payload
pack.write_bytes(pck)
# Keep the PE runtime exactly as before, update the embedded pack section length.
pe=struct.unpack_from('<I',exe,60)[0]
sections=struct.unpack_from('<H',exe,pe+6)[0];optional=struct.unpack_from('<H',exe,pe+20)[0]
for i in range(sections):
 pos=pe+24+optional+40*i
 if exe[pos:pos+3]==b'pck':
  struct.pack_into('<II',exe,pos+16,len(pck)+12,len(exe))
  break
else:raise ValueError('pck section missing')
with out.open('wb') as f:f.write(exe);f.write(pck);f.write(struct.pack('<Q',len(pck)));f.write(b'GDPC')
print(out, out.stat().st_size, 'bytes; pack files',len(data))
