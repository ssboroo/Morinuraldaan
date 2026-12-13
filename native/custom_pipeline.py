"""Build optimized user-generated assets from the supplied Hunyuan exports."""
import bpy, sys, math
from pathlib import Path
from mathutils import Vector,Matrix,kdtree
args=sys.argv[sys.argv.index("--")+1:]
src=Path(args[0]); dest=Path(args[1]); dest.mkdir(parents=True,exist_ok=True)
def reset():bpy.ops.wm.read_factory_settings(use_empty=True)
def load(path):
    if path.suffix.lower()=='.obj':bpy.ops.wm.obj_import(filepath=str(path))
    else:bpy.ops.import_scene.gltf(filepath=str(path))
    return [o for o in bpy.context.selected_objects if o.type=='MESH'] or [o for o in bpy.context.scene.objects if o.type=='MESH']
def reduce(obj,target):
    bpy.ops.object.select_all(action='DESELECT'); obj.select_set(True);bpy.context.view_layer.objects.active=obj
    if len(obj.data.polygons)>target:
        mod=obj.modifiers.new("Game LOD","DECIMATE");mod.ratio=target/len(obj.data.polygons)
        bpy.ops.object.modifier_apply(modifier=mod.name)
    for p in obj.data.polygons:p.use_smooth=True
def resize_images(max_size=1536):
    for im in bpy.data.images:
        if im.size[0]>max_size or im.size[1]>max_size:
            v=max(im.size);im.scale(max(1,int(im.size[0]*max_size/v)),max(1,int(im.size[1]*max_size/v)))
            try:im.pack()
            except:pass
def export(path,anim=False):
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',export_animations=anim,export_skins=anim,export_nla_strips=anim)
# Transfer the proven quadruped skeleton and animations to the user's chestnut horse.
reset()
template=Path(args[2]);load(template)
rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
old=next(o for o in bpy.context.scene.objects if o.type=='MESH' and o.vertex_groups)
# glTF imports actions into NLA tracks; keep them, and use rest geometry for weight transfer.
rig.data.pose_position='REST'
before=set(bpy.data.objects)
load(src/'4'/'base_basic_pbr.glb')
new=next(o for o in bpy.data.objects if o not in before and o.type=='MESH')
for v in new.data.vertices:
    p=new.matrix_world@v.co
    v.co=Vector((p.x*0.96,p.y*1.33+0.09,p.z*1.50))
new.matrix_world=Matrix.Identity(4)
reduce(new,105000)
# Nearest weighted mesh neighbors, filtered by side for the lower legs.
kd=kdtree.KDTree(len(old.data.vertices))
for v in old.data.vertices:kd.insert(old.matrix_world@v.co,v.index)
kd.balance()
groups={g.index:new.vertex_groups.new(name=g.name) for g in old.vertex_groups}
for v in new.data.vertices:
    w={}
    for co,i,dist in kd.find_n(v.co,5):
        weight=1/(0.001+dist)**2
        for g in old.data.vertices[i].groups:
            name=old.vertex_groups[g.group].name
            if v.co.z<0.95 and ('Front_' in name or 'Hind_' in name):
                if (v.co.x>0 and name.endswith('_R')) or (v.co.x<0 and name.endswith('_L')):continue
            w[g.group]=w.get(g.group,0)+weight*g.weight
    chosen=sorted(w.items(),key=lambda k:k[1],reverse=True)[:4];total=sum(z for _,z in chosen)
    if total>0:
        for g,val in chosen:groups[g].add([v.index],val/total,'REPLACE')
    else:new.vertex_groups['Spine'].add([v.index],1,'REPLACE')
new.parent=rig
mod=new.modifiers.new('Horse Skeleton','ARMATURE');mod.object=rig
for o in list(bpy.context.scene.objects):
    if o not in (new,rig):bpy.data.objects.remove(o,do_unlink=True)
rig.data.pose_position='POSE'
# Imported NLA tracks already contain the six clips.
print('horse tracks',[(t.name,[s.name for s in t.strips]) for t in rig.animation_data.nla_tracks],flush=True)
resize_images(2048)
export(dest/'horse.glb',True)
# Gate and saddle retain user PBR maps and a game-ready triangle budget.
for name,index,budget in [('gate',0,65000),('saddle',1,65000),('rider_source',3,85000)]:
    reset();obj=load(src/str(index)/'base_basic_pbr.glb')[0];reduce(obj,budget);resize_images(1536);export(dest/(name+'.glb'))
# OBJ ger with explicitly assigned original PBR textures.
reset();obj=load(src/'2'/'base.obj')[0];reduce(obj,65000)
mat=bpy.data.materials.new('Ger user PBR');mat.use_nodes=True
nodes=mat.node_tree.nodes;links=mat.node_tree.links;bs=nodes.get('Principled BSDF')
for file,socket,srgb in [('texture_diffuse.png','Base Color',True),('texture_roughness.png','Roughness',False),('texture_metallic.png','Metallic',False),('texture_normal.png','Normal',False)]:
    tex=nodes.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(str(src/'2'/file));tex.image.colorspace_settings.name='sRGB' if srgb else 'Non-Color'
    if socket=='Normal':
        normal=nodes.new('ShaderNodeNormalMap');links.new(tex.outputs['Color'],normal.inputs['Color']);links.new(normal.outputs['Normal'],bs.inputs[socket])
    else:links.new(tex.outputs['Color'],bs.inputs[socket])
obj.data.materials.clear();obj.data.materials.append(mat)
resize_images(1536)
export(dest/'ger.glb')
print('CUSTOM PACK READY',flush=True)
