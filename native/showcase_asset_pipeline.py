import bpy, sys
from pathlib import Path
out=Path(__file__).resolve().parent/'assets'/'custom'
source=Path(sys.argv[sys.argv.index('--')+1])
for k,name,budget in [('a','grandstand',70000),('b','mountain',45000),('c','shagai',3000)]:
 bpy.ops.wm.read_factory_settings(use_empty=True)
 p=source/k
 if k=='b':
  bpy.ops.wm.obj_import(filepath=str(p/'base.obj'))
  o=next(o for o in bpy.context.scene.objects if o.type=='MESH')
  mat=bpy.data.materials.new('Altai PBR');mat.use_nodes=True;nodes=mat.node_tree.nodes;links=mat.node_tree.links;bs=nodes.get('Principled BSDF')
  for fn,socket in [('texture_diffuse.png','Base Color'),('texture_roughness.png','Roughness'),('texture_metallic.png','Metallic'),('texture_normal.png','Normal')]:
   t=nodes.new('ShaderNodeTexImage');t.image=bpy.data.images.load(str(p/fn));t.image.colorspace_settings.name='sRGB' if socket=='Base Color' else 'Non-Color'
   if socket=='Normal':
    norm=nodes.new('ShaderNodeNormalMap');links.new(t.outputs['Color'],norm.inputs['Color']);links.new(norm.outputs['Normal'],bs.inputs[socket])
   else:links.new(t.outputs['Color'],bs.inputs[socket])
  o.data.materials.clear();o.data.materials.append(mat)
 else:bpy.ops.import_scene.gltf(filepath=str(p/'base_basic_pbr.glb'))
 o=next(o for o in bpy.context.scene.objects if o.type=='MESH')
 bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
 if len(o.data.polygons)>budget:
  m=o.modifiers.new('LOD','DECIMATE');m.ratio=budget/len(o.data.polygons);bpy.ops.object.modifier_apply(modifier=m.name)
 for im in bpy.data.images:
  if max(im.size)>1024:
   ratio=1024/max(im.size);im.scale(max(1,int(im.size[0]*ratio)),max(1,int(im.size[1]*ratio)));im.pack()
 bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',export_animations=False)
 print('DONE',name,flush=True)
