"""Retarget four optimized source horse meshes onto the existing animated GLB rig. Usage: python native/rig_variants.py /path/to/converted-models (a,b,c,d subdirectories with model.glb). Requires numpy/scipy. """
import json,struct,copy,sys
import numpy as np
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation
from pathlib import Path
source=Path(sys.argv[1]);dest=Path(__file__).resolve().parent/'assets'/'custom'
def load(p):
 with open(p,'rb') as f:
  f.read(12);n,t=struct.unpack('<II',f.read(8));d=json.loads(f.read(n));n,t=struct.unpack('<II',f.read(8));b=bytearray(f.read(n))
 return d,b
DT={5120:'i1',5121:'u1',5122:'<i2',5123:'<u2',5125:'<u4',5126:'<f4'};N={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}
def arr(d,b,i):
 a=d['accessors'][i];v=d['bufferViews'][a['bufferView']];dt=np.dtype(DT[a['componentType']]);n=N[a['type']]
 return np.ndarray((a['count'],n),dtype=dt,buffer=b,offset=v.get('byteOffset',0)+a.get('byteOffset',0),strides=(v.get('byteStride',n*dt.itemsize),dt.itemsize))
def append_view(d,b,blob,target=None):
 b+=b'\0'*((-len(b))%4);v={'buffer':0,'byteOffset':len(b),'byteLength':len(blob)}
 if target:v['target']=target
 d['bufferViews'].append(v);b+=blob;return len(d['bufferViews'])-1
def append_arr(d,b,a,typ,ct,target=34962):
 v=append_view(d,b,a.tobytes(),target);ac={'bufferView':v,'componentType':ct,'count':len(a),'type':typ}
 if typ=='VEC3' and ct==5126:ac.update(min=a.min(0).tolist(),max=a.max(0).tolist())
 d['accessors'].append(ac);return len(d['accessors'])-1
def save(p,d,b):
 b+=b'\0'*((-len(b))%4);d['buffers']=[{'byteLength':len(b)}];j=json.dumps(d,separators=(',',':')).encode();j+=b' '*((-len(j))%4)
 p.write_bytes(struct.pack('<III',0x46546C67,2,12+8+len(j)+8+len(b))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(b),0x004E4942)+b)
t,tb=load(dest/'horse.glb');ta=t['meshes'][0]['primitives'][0]['attributes'];tp=arr(t,tb,ta['POSITION']).copy();tj=arr(t,tb,ta['JOINTS_0']).copy();tw=arr(t,tb,ta['WEIGHTS_0']).copy();lo=tp.min(0);hi=tp.max(0);dim=hi-lo;kdt=cKDTree(tp)
meta={}
for label,index in [('a',2),('b',4),('c',3),('d',1)]:
 d,b=load(source/label/'model.glb');pr=d['meshes'][0]['primitives'][0];a=pr['attributes'];node=next(n for n in d['nodes'] if 'mesh' in n)
 src=arr(d,b,a['POSITION']).copy();normal=arr(d,b,a['NORMAL']).copy();rot=Rotation.from_quat(node.get('rotation',[0,0,0,1]));src=rot.apply(src);normal=rot.apply(normal)
 # Head is the elevated end. Source models face +Z before mounted Y=PI.
 top=src[:,1]>src[:,1].min()+0.82*(src[:,1].max()-src[:,1].min())
 if np.mean(src[top,2])<0:src[:,[0,2]]*=-1;normal[:,[0,2]]*=-1
 sl=src.min(0);sh=src.max(0);sd=sh-sl
 factors=dim/sd
 p=(src-sl)*factors+lo
 # map into bind space, but reverse the mapping at runtime for exact original proportions.
 norm=normal/factors;norm/=np.maximum(np.linalg.norm(norm,axis=1,keepdims=True),1e-8)
 arr(d,b,a['POSITION'])[:]=p;d['accessors'][a['POSITION']].update(min=p.min(0).tolist(),max=p.max(0).tolist())
 arr(d,b,a['NORMAL'])[:]=norm
 dist,ids=kdt.query(p,k=6,workers=4);coef=1/(dist+0.003)**2;coef/=coef.sum(1,keepdims=True)
 accum=np.zeros((len(p),len(t['skins'][0]['joints'])),dtype=np.float32)
 rows=np.arange(len(p))
 for q in range(6):
  for j in range(4):
   np.add.at(accum,(rows,tj[ids[:,q],j]),tw[ids[:,q],j]*coef[:,q])
 # Remove opposite-side leg influences explicitly to avoid inter-leg skin bridges.
 names=[t['nodes'][k].get('name','') for k in t['skins'][0]['joints']]
 for j,name in enumerate(names):
  if ('_L' in name or '_R' in name) and ('Front_' in name or 'Hind_' in name):
   opposite=(p[:,0]<-0.025) if '_L' in name else (p[:,0]>0.025)
   accum[opposite,j]=0
 js=np.argsort(accum,axis=1)[:,-4:][:,::-1].astype('u1');ws=np.take_along_axis(accum,js,axis=1);ws/=np.maximum(ws.sum(1,keepdims=True),1e-8)
 a['JOINTS_0']=append_arr(d,b,js,'VEC4',5121);a['WEIGHTS_0']=append_arr(d,b,ws.astype('<f4'),'VEC4',5126)
 # Keep only original animation and skin data; reuse the original node hierarchy.
 vm={};am={}
 def ac(i):
  if i in am:return am[i]
  a=copy.deepcopy(t['accessors'][i]);v=a.get('bufferView')
  if v is not None:
   if v not in vm:
    o=t['bufferViews'][v];start=o.get('byteOffset',0);vm[v]=append_view(d,b,tb[start:start+o['byteLength']],o.get('target'))
    if 'byteStride' in o:d['bufferViews'][vm[v]]['byteStride']=o['byteStride']
   a['bufferView']=vm[v]
  d['accessors'].append(a);am[i]=len(d['accessors'])-1;return am[i]
 d['nodes']=copy.deepcopy(t['nodes']);d['scenes']=copy.deepcopy(t['scenes']);d['scene']=t.get('scene',0)
 d['skins']=copy.deepcopy(t['skins'])
 for sk in d['skins']:sk['inverseBindMatrices']=ac(sk['inverseBindMatrices'])
 d['animations']=copy.deepcopy(t['animations'])
 for anim in d['animations']:
  for sp in anim['samplers']:sp['input']=ac(sp['input']);sp['output']=ac(sp['output'])
 # Original horse proportions, scaled to head/ear height (~1.96m).
 uniform=1.96/sd[1]
 correction=uniform/factors
 # Ground origin follows template min, which is within 1mm of zero.
 world=p*correction
 # Back under central saddle, near rear of center, highest centerline surface.
 z=-world[:,2];x=world[:,0];y=world[:,1]
 zone=(abs(z-.20)<.09)&(abs(x)<.15)
 back=float(np.quantile(y[zone],.96)) if zone.any() else 1.45
 seat=float(np.clip(back+.22,1.45,1.88))
 meta[str(index)]={'scale':correction.tolist(),'seat':seat}
 save(dest/f'horse_variant_{index}.glb',d,b)
 print(label,index,'proportion',correction,'seat',seat,'animations',len(d['animations']),flush=True)
(dest/'horse_variants.json').write_text(json.dumps(meta))
