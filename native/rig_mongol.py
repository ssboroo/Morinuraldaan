"""Create a skinned mounted rider from the CC0 Mongolian Man in Deel model.
Run: blender -b -t 4 -P rig_mongol.py -- assets/mongol-man.glb assets/mongol-rider-rig.glb
"""
import bpy, sys, math
from mathutils import Vector, Matrix, Quaternion
from pathlib import Path
args=sys.argv[sys.argv.index("--")+1:]
source,target=[str(Path(a).resolve()) for a in args]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=source)
mesh=next(o for o in bpy.context.scene.objects if o.type=="MESH")
# Normalize standing body to 1.80 m with glTF forward +Z (Blender -Y).
world=[mesh.matrix_world@v.co for v in mesh.data.vertices]
low=min(v.z for v in world);high=max(v.z for v in world)
factor=1.80/(high-low)
for v,p in zip(mesh.data.vertices,world):
    v.co=Vector((p.x*factor,p.y*factor,(p.z-low)*factor))
mesh.matrix_world=Matrix.Identity(4)
# Create anatomical skeleton, with explicit named joint hierarchy.
armature=bpy.data.armatures.new("MongolRiderSkeleton")
rig=bpy.data.objects.new("MongolRider",armature)
bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig
rig.select_set(True);mesh.select_set(False)
bpy.ops.object.mode_set(mode="EDIT")
def bone(name,head,tail,parent=None):
    b=armature.edit_bones.new(name);b.head=head;b.tail=tail
    if parent:b.parent=armature.edit_bones[parent]
    return b
bone("Hips",(0,0,0.91),(0,0,1.04))
bone("Spine",(0,0,1.04),(0,0,1.26),"Hips")
bone("Chest",(0,0,1.26),(0,0,1.47),"Spine")
bone("Neck",(0,0,1.47),(0,-.015,1.55),"Chest")
bone("Head",(0,-.015,1.55),(0,-.015,1.78),"Neck")
for side,sign in [('L',1),('R',-1)]:
    bone("UpperArm_"+side,(.195*sign,0,1.38),(.296*sign,0,1.10),"Chest")
    bone("LowerArm_"+side,(.296*sign,0,1.10),(.346*sign,-.01,.91),"UpperArm_"+side)
    bone("Hand_"+side,(.346*sign,-.01,.91),(.35*sign,-.01,.81),"LowerArm_"+side)
    bone("UpperLeg_"+side,(.12*sign,0,.91),(.15*sign,0,.48),"Hips")
    bone("LowerLeg_"+side,(.15*sign,0,.48),(.18*sign,.015,.12),"UpperLeg_"+side)
    bone("Foot_"+side,(.18*sign,.015,.12),(.18*sign,-.105,.055),"LowerLeg_"+side)
bpy.ops.object.mode_set(mode="OBJECT")
groups={b.name:mesh.vertex_groups.new(name=b.name) for b in armature.bones}
def mix(x,a,b):
    return max(0,min(1,(x-a)/(b-a)))
def segment_distance(p,a,b):
    d=b-a
    return (p-(a+d*max(0,min(1,(p-a).dot(d)/d.length_squared)))).length
def nearest(p,names):
    vals=[]
    for name in names:
        b=armature.bones[name]
        d=segment_distance(p,b.head_local,b.tail_local)
        vals.append((name,1/(d*d+.004)**2))
    vals=sorted(vals,key=lambda x:x[1],reverse=True)[:3]
    total=sum(v for _,v in vals)
    return {n:v/total for n,v in vals}
for vert in mesh.data.vertices:
    x,y,z=vert.co
    side='L' if x>=0 else 'R'
    # Arms and cuffs remain separated from the long robe.
    if .74<z<1.19:
        arm_mask=mix(abs(x),.247,.265)
    elif 1.19<=z<1.48:
        arm_mask=mix(abs(x),.18,.26)*mix(1.48-z,0,.12)
    else:arm_mask=0
    body={}
    if z>1.43:
        body=nearest(vert.co,["Neck","Head","Chest"])
    elif z>.94:
        body=nearest(vert.co,["Hips","Spine","Chest","Neck"])
    elif z>.31:
        # Deel skirt drapes across the saddle using smooth bilateral weights.
        hips=mix(z,.65,.94)*.85
        l=mix(x,-.12,.12); leg=1-hips
        body={"Hips":hips,"UpperLeg_L":leg*l,"UpperLeg_R":leg*(1-l)}
        if z<.47:
            shank=(1-mix(z,.31,.47))*.48
            body["UpperLeg_"+side]*=(1-shank)
            body["LowerLeg_"+side]=shank*leg*(l if side=='L' else 1-l)
    else:
        body=nearest(vert.co,["LowerLeg_"+side,"Foot_"+side])
    weights={k:v*(1-arm_mask) for k,v in body.items()}
    if arm_mask>0:
        upper=mix(z,1.07,1.18)
        hand=1-mix(z,.88,.96)
        lower=max(0,1-upper-hand)
        for k,v in [("UpperArm_"+side,upper),("LowerArm_"+side,lower),("Hand_"+side,hand)]:
            weights[k]=weights.get(k,0)+v*arm_mask
    weights=sorted(weights.items(),key=lambda x:x[1],reverse=True)[:4]
    total=sum(v for _,v in weights)
    for name,value in weights:
        if value>0.00001:groups[name].add([vert.index],value/total,'REPLACE')
mesh.parent=rig
mod=mesh.modifiers.new("Mounted skin","ARMATURE");mod.object=rig
# A tailored toortsog with eight stitched panels and a red crown knot.
top=[v.co for v in mesh.data.vertices if v.co.z>1.724]
cx=sum(v.x for v in top)/len(top)
cy=sum(v.y for v in top)/len(top)
verts=[]; faces=[]; cloth=[]
rings=[(1.711,.112),(1.723,.117),(1.754,.119),(1.762,.119),(1.80,.097),(1.834,.052),(1.843,.017),(1.852,.023),(1.874,.016),(1.88,.001)]
for j,(z,r) in enumerate(rings):
    for i in range(64):
        a=math.tau*i/64
        verts.append((cx+r*math.cos(a),cy+r*1.09*math.sin(a),z))
        if j:
            k=(j-1)*64+i
            n=(j-1)*64+(i+1)%64
            faces.append((k,n,n+64,k+64))
            cloth.append(2 if j>=7 else 1 if j in (1,3) or (j>3 and i%8==0) else 0)
cap=bpy.data.meshes.new("Toortsog")
cap.from_pydata(verts,[],faces)
for name,rgb in [("Indigo silk",(.018,.037,.095)),("Gold braid",(.86,.44,.08)),("Red knot",(.72,.028,.015))]:
    fabric=bpy.data.materials.new(name)
    fabric.diffuse_color=(*rgb,1)
    fabric.metallic=.38 if name=="Gold braid" else 0
    cap.materials.append(fabric)
for face,idx in zip(cap.polygons,cloth):
    face.material_index=idx
    face.use_smooth=True
hat=bpy.data.objects.new("Naadam_Toortsog",cap)
bpy.context.collection.objects.link(hat)
hat.parent=rig
hat.vertex_groups.new(name="Head").add(list(range(len(verts))),1,'REPLACE')
hat.modifiers.new("Head skin","ARMATURE").object=rig
# Project the edging and fasteners onto the scanned deel before posing.
from mathutils.bvhtree import BVHTree
surface=BVHTree.FromPolygons([v.co.copy() for v in mesh.data.vertices],
                           [list(p.vertices) for p in mesh.data.polygons])
trim=[]; panels=[]; links=[]; palette=[]
def point(x,z):
    p,_,face,_=surface.ray_cast(Vector((x,-.54,z)),Vector((0,1,0)),1.1)
    if p is None:return None
    ids=mesh.data.polygons[face].vertices
    v=min((mesh.data.vertices[k] for k in ids),key=lambda v:(v.co-p).length)
    return p+Vector((0,-.005,0)),[(mesh.vertex_groups[g.group].name,g.weight) for g in v.groups]
def strand(points,radius,index):
    last=None
    for sample in points:
        if sample is None:
            last=None
            continue
        p,weights=sample
        start=len(trim)
        for j in range(8):
            angle=j*math.pi/4
            trim.append(p+Vector((radius*math.cos(angle),radius*math.sin(angle),0)))
            links.append(weights)
            if last is not None:
                k=(j+1)%8
                panels.append((last+j,last+k,start+k,start+j))
                palette.append(index)
        last=start
def bead(sample,size,idx):
    if sample is None:return
    p,weights=sample
    start=len(trim)
    for j in range(7):
        a=math.pi*(j/6-.5)
        for k in range(10):
            b=math.tau*k/10
            trim.append(p+Vector((math.cos(b)*math.cos(a)*size[0],math.sin(b)*math.cos(a)*size[1],math.sin(a)*size[2])))
            links.append(weights)
            if j:
                n=start+(j-1)*10
                l=(k+1)%10
                panels.append((n+k,n+l,n+10+l,n+10+k))
                palette.append(idx)
def flap(z):return -.117+.166*mix(z,1.34,1.435)
for dx,r,idx in [(0,.008,0),(.008,.003,1)]:
    strand([point(flap(1.066+i*.006)+dx,1.066+i*.006) for i in range(62)],r,idx)
for z in (1.12,1.222,1.325,1.377):
    x=flap(z)
    bead(point(x,z),(.034,.007,.005),1)
    bead(point(x+.025,z),(.011,.011,.012),1)
bead(point(0,1.016),(.053,.013,.032),1)
bead(point(0,1.016),(.035,.019,.021),2)
if panels:
    details=bpy.data.meshes.new('Deel braid')
    details.from_pydata(trim,[],panels)
    for m in cap.materials:details.materials.append(m)
    for face,i in zip(details.polygons,palette):
        face.material_index=i
        face.use_smooth=True
    clasp=bpy.data.objects.new("Silk_piping",details)
    bpy.context.collection.objects.link(clasp)
    clasp.parent=rig
    bones={b.name:clasp.vertex_groups.new(name=b.name) for b in armature.bones}
    for i,weights in enumerate(links):
        for n,w in weights:bones[n].add([i],w,'REPLACE')
    clasp.modifiers.new('Costume skin','ARMATURE').object=rig
# Set pose direction in armature coordinates; preserve each bone's rest length.
def orient(name,direction):
    bpy.context.view_layer.update()
    pb=rig.pose.bones[name]
    current=(pb.tail-pb.head).normalized()
    q=current.rotation_difference(Vector(direction).normalized())
    p=pb.head.copy()
    pb.matrix=Matrix.Translation(p)@q.to_matrix().to_4x4()@Matrix.Translation(-p)@pb.matrix
    bpy.context.view_layer.update()
def seated(phase=0,active=False):
    for pb in rig.pose.bones:
        pb.rotation_mode='QUATERNION';pb.matrix_basis=Matrix.Identity(4)
    bpy.context.view_layer.update()
    a=math.sin(phase) if active else 0
    orient("Spine",(0,(-.33 if active else -.14)-.07*a,1))
    orient("Chest",(0,(-.41 if active else -.23)-.09*a,1))
    orient("Neck",(0,.10,1))
    orient("Head",(0,.14,1))
    for side,sign in [('L',1),('R',-1)]:
        orient("UpperLeg_"+side,(.61*sign,-.66,-.45))
        orient("LowerLeg_"+side,(.22*sign,.25,-.95))
        orient("Foot_"+side,(0,-.95,.08))
        orient("UpperArm_"+side,(.19*sign,-.59,-.80))
        orient("LowerArm_"+side,(-.14*sign,-.98,.16+.04*a))
        orient("Hand_"+side,(0,-1,-.1))
    bpy.context.view_layer.update()
def action(name,active):
    act=bpy.data.actions.new(name)
    rig.animation_data_create();rig.animation_data.action=act
    for frame in [1,5,8,12,15,19,22,26,30]:
        bpy.context.scene.frame_set(frame)
        seated(2*math.pi*(frame-1)/29,active)
        for pb in rig.pose.bones:
            pb.keyframe_insert(data_path="rotation_quaternion",frame=frame,group=pb.name)
            pb.keyframe_insert(data_path="location",frame=frame,group=pb.name)
    act.use_fake_user=True
    return act
idle=action("Mounted_Idle",False)
gallop=action("Mounted_Gallop",True)
# Export two NLA tracks so animation names survive Godot import.
rig.animation_data.action=None
for act in [idle,gallop]:
    tr=rig.animation_data.nla_tracks.new();tr.name=act.name
    strip=tr.strips.new(act.name,1,act);strip.name=act.name
bpy.context.scene.render.fps=30
bpy.context.scene.frame_set(1)
bpy.ops.export_scene.gltf(filepath=target,export_format='GLB',export_animations=True,export_nla_strips=True,export_skins=True)
print("RIG READY",target,len(mesh.data.vertices))
# Low-detail spectator asset uses the same authentic costume and textures.
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=source)
spectator=next(o for o in bpy.context.scene.objects if o.type=="MESH")
bpy.context.view_layer.objects.active=spectator
spectator.select_set(True)
modifier=spectator.modifiers.new("CrowdLod","DECIMATE")
modifier.ratio=0.14
bpy.ops.object.modifier_apply(modifier=modifier.name)
crowd_path=str(Path(target).with_name("mongol-crowd.glb"))
bpy.ops.export_scene.gltf(filepath=crowd_path,export_format='GLB',export_animations=False)
print("CROWD LOD READY",crowd_path)
