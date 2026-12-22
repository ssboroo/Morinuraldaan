extends Control
const Heritage=preload("res://heritage_theme.gd")
var glass_panels:Array[ColorRect]=[]
var speed_ring:TextureProgressBar
var stamina_ring:TextureProgressBar
var track_bar:ProgressBar
var rank:=1
var gait="Idle"
var display_speed:float=0
var display_progress:float=0
var display_energy:float=100
var display_markers:Array[float]=[]
var fresh=true
var boost_tween:Tween
var boost_state=false
var speed_lines:ShaderMaterial
var boost_intensity:float=0.0
var split_text:=""
var split_until:=0.0
func show_split(quarter:int,seconds:float,best:float)->void:
	split_until=seconds+4.0
	split_text="%d%%  ·  %.2f сек"%[quarter*25,seconds]
	if best>0:
		var diff:=seconds-best*quarter/4.0
		split_text+="  ·  Рекордын хэмнэлээс %.2f сек %s"%[absf(diff),"түрүүнд" if diff<0 else "хойно"]

func reset_display()->void:
	split_until=0.0
	split_text=""
	fresh=true
	display_speed=0
	display_progress=0
	display_energy=100
	display_markers.clear()
	marker_data.clear()
	warning=""
	set_boost(false)
func set_boost(value:bool)->void:
	if boost_state==value or not speed_lines:return
	boost_state=value
	if boost_tween:boost_tween.kill()
	boost_tween=create_tween()
	boost_tween.tween_method(func(v:float):
		boost_intensity=v
		speed_lines.set_shader_parameter("intensity",v),boost_intensity,1.0 if value else 0.0,.18 if value else .4)
func _process(dt:float)->void:
	if not visible:return
	var k=1.0 if fresh else 1.0-exp(-15.*dt)
	display_speed=lerpf(display_speed,speed,k)
	display_progress=lerpf(display_progress,progress,k)
	display_energy=lerpf(display_energy,energy,k)
	var reset=display_markers.size()!=marker_data.size()
	if reset:display_markers.resize(marker_data.size())
	for i in range(marker_data.size()):
		display_markers[i]=marker_data[i] if reset else lerpf(display_markers[i],marker_data[i],k)
	fresh=start_count>0
	layout_hud()
	queue_redraw()

var portrait:Texture2D
var rank_flash:=0.0
var weather_name:=""
var racers:=8
var elapsed:=0.0
var speed:=0.0
var energy:=100.0
var progress:=0.0
var remaining:=900.0
var tokens:=0
var jumping:=false
var race_name:=""
var online:=false
var start_count:=0.0
var warning:=""
var boost_count:=0
var marker_data:Array[float]=[]
var route_offsets:Array[float]=[]
var urgency=1.
var guidance=""
var gold:=Color("#ff783d")
const MINT=Color("#70f5db")
const INK=Color("#061923")
const PLATE=Color("#061923dd")
const GRAY=Color("#b8d4da")
var white:=Color("#f5f1e8")
var muted:=Color("#e1dfd1")
var serif:Font=ThemeDB.fallback_font
var sans:Font=ThemeDB.fallback_font
func _ready()->void:
	theme=Heritage.create()
	for i in range(5):
		var g=ColorRect.new()
		g.color=PLATE
		g.mouse_filter=Control.MOUSE_FILTER_IGNORE
		g.show_behind_parent=true
		add_child(g)
		glass_panels.append(g)
	track_bar=ProgressBar.new()
	track_bar.show_percentage=false
	track_bar.min_value=0
	track_bar.max_value=1
	track_bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
	track_bar.show_behind_parent=true
	var bg=StyleBoxFlat.new()
	bg.bg_color=Color("#34424e")
	var fill=StyleBoxFlat.new()
	fill.bg_color=gold
	track_bar.add_theme_stylebox_override("background",bg)
	track_bar.add_theme_stylebox_override("fill",fill)
	add_child(track_bar)
	speed_ring=make_ring(158,7,54)
	stamina_ring=make_ring(138,4,100)
	var overlay=ColorRect.new()
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.show_behind_parent=true
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	speed_lines=ShaderMaterial.new()
	speed_lines.shader=preload("res://speed_lines.gdshader")
	speed_lines.set_shader_parameter("intensity",0.0)
	overlay.material=speed_lines
	add_child(overlay)
	serif=preload("res://front_art.gd").typeface(900,.14)
	sans=Heritage.action_font()

func label(s:String,p:Vector2,px:int,c:Color=Color("#f5f1e8"),face:Font=null)->void:
	var f:=face if face else sans
	draw_string_outline(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,2,Color(.01,.06,.08,.45))
	draw_string(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func centered(s:String,x:float,y:float,px:int,c:Color=Color("#f5f1e8"),face:Font=null)->void:
	var f:=face if face else sans
	label(s,Vector2(x-f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x/2,y),px,c,f)
func diamond(p:Vector2,r:float,c:Color)->void:
	draw_polyline(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0),p+Vector2(0,-r)]),c,1.6,true)
func make_ring(pixels:int,stroke:float,maximum:float)->TextureProgressBar:
	var ring=TextureProgressBar.new()
	var texture=Heritage.ring(pixels,stroke)
	ring.texture_under=texture
	ring.texture_progress=texture
	ring.tint_under=Color("#69888d7f")
	ring.tint_progress=gold
	ring.fill_mode=TextureProgressBar.FILL_CLOCKWISE
	ring.radial_initial_angle=135
	ring.radial_fill_degrees=270
	ring.max_value=maximum
	ring.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ring.size=Vector2(pixels,pixels)
	add_child(ring)
	return ring
func layout_hud()->void:
	var w=size.x
	var h=size.y
	var show_data=start_count<=0
	var boxes=[Rect2(24,23,194,67),Rect2(w*.5-216,23,432,67),Rect2(w-274,23,188,46),Rect2(24,h-175,113,151),Rect2(w-192,h-192,168,168)]
	for i in range(glass_panels.size()):
		var rect:Rect2=boxes[i]
		glass_panels[i].position=rect.position
		glass_panels[i].size=rect.size
		glass_panels[i].visible=show_data and i!=4
	track_bar.position=Vector2(w*.5-195,69)
	track_bar.size=Vector2(390,5)
	track_bar.value=display_progress
	track_bar.visible=show_data
	var c=Vector2(w-108,h-108)
	speed_ring.position=c-speed_ring.size*.5
	stamina_ring.position=c-stamina_ring.size*.5
	speed_ring.value=display_speed*3.6
	stamina_ring.value=display_energy
	speed_ring.visible=show_data
	stamina_ring.visible=show_data
	stamina_ring.tint_progress=Color("#ff5245") if energy<25 else MINT
func update_hud(new_speed:float,stamina:float,new_rank:int,new_progress:float,time:float)->void:
	speed=new_speed
	energy=clampf(stamina,0,100)
	rank=new_rank
	progress=clampf(new_progress,0,1)
	elapsed=maxf(0,time)
func _draw()->void:
	var w=size.x
	var h=size.y
	var cx=w*.5
	if w<300 or h<250:return
	if start_count>0:
		var seconds=maxi(1,ceili(start_count))
		var pos=Vector2(cx,h*.66)
		draw_circle(pos,58,PLATE,true,-1,true)
		draw_arc(pos,54,-PI*.5,TAU*fposmod(start_count,1.)-PI*.5,72,gold,4,true)
		centered(str(seconds),cx,pos.y+24,66,white,serif)
		draw_rect(Rect2(cx-156,pos.y+69,312,50),PLATE)
		centered(race_name,cx,pos.y+101,20,white)
		return
	var total=int(elapsed)
	var stamp="%02d:%02d.%02d"%[total/60,total%60,int(fmod(elapsed,1.)*100)]
	draw_rect(Rect2(24,23,5,67),gold)
	centered(str(rank),69,73,40 if rank<100 else 31,gold if rank_flash<=0 else MINT,serif)
	draw_line(Vector2(105,36),Vector2(105,77),Color(GRAY,.4))
	label("БАЙР / %d"%racers,Vector2(118,49),13,GRAY)
	label(stamp,Vector2(118,72),16,white)
	label(race_name,Vector2(cx-195,52),16,white)
	var left="%d М"%ceili(remaining) if remaining<1000 else "%.2f КМ"%(remaining/1000.)
	var pct="%d%%"%roundi(display_progress*100.)
	var right=left+"   /   "+pct
	label(right,Vector2(cx+194-sans.get_string_size(right,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x,52),15,MINT)
	for i in range(1,4):
		var x=cx-195+97.5*i
		draw_line(Vector2(x,66),Vector2(x,77),GRAY,1)
	for t in display_markers:draw_circle(Vector2(cx-195+390*t,71),2.8,white)
	draw_circle(Vector2(cx-195+390*display_progress,71),6,INK)
	draw_circle(Vector2(cx-195+390*display_progress,71),4.5,gold)
	diamond(Vector2(w-253,46),7,gold)
	label("ШАГАЙ",Vector2(w-238,50),11,GRAY)
	label(str(tokens),Vector2(w-190,52),17,white)
	label("ЭРЧ",Vector2(w-151,50),11,MINT)
	label("×%d"%boost_count,Vector2(w-119,52),16,white)
	var dial=Vector2(w-108,h-108)
	draw_circle(dial,84,PLATE,true,-1,true)
	for n in range(19):
		var axis=Vector2.RIGHT.rotated(deg_to_rad(135.+n*15))
		draw_line(dial+axis*80,dial+axis*(85 if n%3==0 else 82),white if n%3==0 else GRAY,1.5,true)
	centered("%02d"%roundi(display_speed*3.6),dial.x-2,dial.y+5,49,white,serif)
	centered("КМ/Ц",dial.x,dial.y+23,12,GRAY)
	centered("ТАМИР  %d%%"%roundi(display_energy),dial.x,dial.y+49,12,stamina_ring.tint_progress)
	var gait_name={"Idle":"ЗОГСОО","Walk":"АЛХАА","Trot":"ШОГШОО","Gallop":"ДАВХИЛ","Canter":"ХАТИРАА"}.get(gait,"ДАВХИЛ")
	centered("ҮСРЭЛТ" if jumping else ("ХУРД" if boost_state else gait_name),dial.x,dial.y-32,12,gold)
	var route=PackedVector2Array()
	for i in range(81):
		var x=clampf(route_offsets[i]*.62,-39.,39.) if route_offsets.size()==81 else 0.
		route.append(Vector2(81+x,h-43.-i*1.37))
	draw_polyline(route,Color("#59717c"),5,true)
	draw_polyline(route,white,1.4,true)
	for t in display_markers:draw_circle(route[clampi(roundi(t*80),0,80)],3.,MINT)
	var here=route[clampi(roundi(display_progress*80),0,80)]
	draw_circle(here,7,INK)
	draw_colored_polygon([here+Vector2(0,-8),here+Vector2(6,6),here+Vector2(0,3),here+Vector2(-6,6)],gold)
	draw_line(route[-1]-Vector2(8,0),route[-1]+Vector2(8,0),gold,3)
	if elapsed<split_until:
		draw_rect(Rect2(cx-263,157,526,32),PLATE)
		centered(split_text,cx,179,14,MINT)
	if not warning.is_empty():
		var col=Color("#ff7351") if urgency<.23 else gold
		if guidance=="ОДОО ҮСЭР" or guidance=="ЗӨВ ЧИГЛЭЛ":col=MINT
		var anchor=h-115
		draw_rect(Rect2(cx-150,anchor,300,70),PLATE)
		centered(warning,cx,anchor+24,15,white)
		centered(guidance,cx,anchor+51,19,col)
		draw_rect(Rect2(cx-150,anchor+66,300*clampf(1.-urgency,0.,1.),4),col)
	elif Input.is_physical_key_pressed(KEY_TAB):
		draw_rect(Rect2(cx-205,h-69,410,39),PLATE)
		centered("%d FPS    /    %d МОРЬ    /    %s"%[Engine.get_frames_per_second(),racers,weather_name],cx,h-43,15,white)
