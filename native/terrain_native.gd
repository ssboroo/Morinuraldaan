extends RefCounted
## Native Terrain3D integration with explicit external library dependency.
const EXTENSION="res://addons/terrain_3d/terrain.gdextension"
static func build(world:Node3D)->Node3D:
	if not FileAccess.file_exists(EXTENSION):return null
	if not ClassDB.class_exists("Terrain3D"):
		var status=GDExtensionManager.load_extension(EXTENSION)
		if status!=GDExtensionManager.LOAD_STATUS_OK and status!=GDExtensionManager.LOAD_STATUS_ALREADY_LOADED:
			return null
	if not ClassDB.class_exists("Terrain3D"):return null
	var t=ClassDB.instantiate("Terrain3D")
	t.name="NativeTerrain3D"
	t.region_size=256
	t.vertex_spacing=4.0
	world.add_child(t)
	if t.has_method("set_camera"):t.set_camera(world.game.camera)
	t.material.world_background=0
	t.material.auto_shader=true
	t.material.set_shader_param("auto_slope",5.0)
	t.assets=ClassDB.instantiate("Terrain3DAssets")
	for i in range(2):
		var a=ClassDB.instantiate("Terrain3DTextureAsset")
		a.name="Meadow" if i==0 else "Rock"
		var albedo:Texture2D=preload("res://assets/meadow-grass.jpg") if i==0 else world.game.external_texture("rock_ground_diff.jpg")
		var normal:Texture2D=preload("res://assets/meadow-normal.jpg") if i==0 else world.game.external_texture("rock_ground_normal.jpg")
		a.albedo_texture=packed_texture(albedo,1.0,2048 if world.game.quality_mode==2 else 1024)
		a.normal_texture=packed_texture(normal,.85,2048 if world.game.quality_mode==2 else 1024)
		a.uv_scale=.32
		t.assets.set_texture(i,a)
	var img=Image.create_empty(512,512,false,Image.FORMAT_RF)
	for z in range(512):
		for x in range(512):
			img.set_pixel(x,z,Color(world.height_field(x*4.0-1024.0,z*4.0-1024.0),0,0,1))
	t.data.import_images([img,null,null],Vector3(-1024,0,-1024),0.0,1.0)
	var sample:float=t.data.get_height(Vector3(-124,0,60))
	if not is_finite(sample) or absf(sample-world.height_field(-124,60))>.15:
		world.remove_child(t)
		t.queue_free()
		return null
	return t

static func packed_texture(source:Texture2D,alpha:float,size:int)->Texture2D:
	if source==null:return null
	var img=source.get_image()
	if img.is_compressed():img.decompress()
	img.resize(size,size,Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGBA8)
	# Terrain3D expects alpha height or roughness; uniform fallback where the scan has no channel.
	var bytes=img.get_data()
	for i in range(3,bytes.size(),4):bytes[i]=int(alpha*255.0)
	img=Image.create_from_data(img.get_width(),img.get_height(),false,Image.FORMAT_RGBA8,bytes.slice(0,img.get_width()*img.get_height()*4))
	# Terrain3D texture arrays use matching dimensions.
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func wet(t:Node3D,amount:float,tint:Color=Color.WHITE)->void:
	if not is_instance_valid(t):return
	for i in range(2):
		var a=t.assets.get_texture(i)
		if a:
			a.roughness=-.32*amount
			a.albedo_color=tint.lerp(tint*Color(.72,.76,.74,1),amount)
