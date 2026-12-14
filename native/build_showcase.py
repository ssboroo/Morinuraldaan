"""Repackage the verified Windows 4.4.1 runtime and existing 4.4 imports.
New models are parsed at runtime from GLB to avoid cross-version import binaries.
"""
from pathlib import Path
import struct, hashlib, subprocess, sys
root=Path(__file__).resolve().parent
# V21 builds on the exact prior standalone package, retaining all its licensed
# assets and imported resources. Pass the prior EXE as the first argument.
old=Path(sys.argv[1]) if len(sys.argv)>1 else root.parent/'dist'/'Khuleg-Cinematic-V22.exe'
out=root.parent/'dist'/'Khuleg-Heritage-V23.exe'
pack=root.parent/'dist'/'Khuleg-Heritage-V23.pck'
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
for name in ['race.gd','main_menu_v23.gd','main_menu_v23.tscn','race_hud_v23.tscn','finish_leaderboard_v23.tscn','steppe_hud.gd','heritage_theme.gd','hover_button.gd','frosted_glass.gdshader','finish_board.gd','presentation.gd','cinematic_camera.gd','derby_hud.gd','speed_lines.gdshader','horse.gd','stable_showroom.gd','open_steppe.gd','steppe_hud.gd','race_audio.gd','ride_surface.gd','hoofprint.gdshader','hoof_ripple.gdshader','steppe_water.gdshader']:
 data[name]=(root/name).read_bytes()
if not (root/'audio'/'heartbeat.pcm').exists() or not (root/'audio'/'breathing.pcm').exists():
 subprocess.run([sys.executable,str(root/'generate_fatigue.py')],check=True)
for name in ['heartbeat','breathing']:
 data['audio/'+name+'.pcm']=(root/'audio'/ (name+'.pcm')).read_bytes()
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
