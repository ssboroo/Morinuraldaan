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
var telemetry_timer:float=0
var telemetry_tween:Tween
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
	if telemetry_tween:telemetry_tween.kill()
	display_speed=0
	display_progress=0
	display_energy=100
	display_markers.clear()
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
	layout_hud()
	telemetry_timer+=dt
	if telemetry_timer<.10:return
	telemetry_timer=0
	if telemetry_tween:telemetry_tween.kill()
	telemetry_tween=create_tween().set_parallel(true)
	telemetry_tween.tween_property(self,"display_speed",speed,.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	telemetry_tween.tween_property(self,"display_progress",progress,.16)
	telemetry_tween.tween_property(self,"display_energy",energy,.16)
	var from:Array[float]=display_markers.duplicate()
	var dest:Array[float]=marker_data.duplicate()
	if from.size()!=dest.size():from=dest.duplicate()
	telemetry_tween.tween_method(func(v:float):
		display_markers.clear()
		for i in range(dest.size()):display_markers.append(lerpf(from[i],dest[i],v)),0.0,1.0,.16)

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
var gold:=Color("#F5A623")
var white:=Color("#f5f1e8")
var muted:=Color("#e1dfd1")
var serif:Font=ThemeDB.fallback_font
var sans:Font=ThemeDB.fallback_font
func _ready()->void:
	theme=Heritage.create()
	for i in range(5):
		var g=Heritage.glass(.78)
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
	speed_ring=make_ring(198,9,54)
	stamina_ring=make_ring(163,7,100)
	var overlay=ColorRect.new()
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.show_behind_parent=true
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	speed_lines=ShaderMaterial.new()
	speed_lines.shader=preload("res://speed_lines.gdshader")
	speed_lines.set_shader_parameter("intensity",0.0)
	overlay.material=speed_lines
	add_child(overlay)
	var f:=SystemFont.new()
	f.font_names=PackedStringArray(["Georgia","DejaVu Serif"])
	serif=f
	var b:=SystemFont.new()
	b.font_names=PackedStringArray(["Segoe UI","DejaVu Sans"])
	b.font_weight=600
	sans=b
func label(s:String,p:Vector2,px:int,c:Color=Color("#f5f1e8"),face:Font=null)->void:
	var f:=face if face else sans
	draw_string_outline(f,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,4,Color(0,0,0,0.8))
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
	ring.tint_under=Color("#39434f")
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
	var boxes=[Rect2(22,20,205,93),Rect2(w*.22,20,w*.56,89),Rect2(w-255,h-263,235,241),Rect2(22,h-290,160,185),Rect2(22,h-96,180,73)]
	for i in range(glass_panels.size()):
		glass_panels[i].position=boxes[i].position
		glass_panels[i].size=boxes[i].size
		glass_panels[i].visible=show_data
	track_bar.position=Vector2(w*.25,73)
	track_bar.size=Vector2(w*.50,6)
	track_bar.value=display_progress
	track_bar.visible=show_data
	var c=Vector2(w-138,h-140)
	speed_ring.position=c-speed_ring.size*.5
	stamina_ring.position=c-stamina_ring.size*.5
	speed_ring.value=display_speed*3.6
	stamina_ring.value=display_energy
	speed_ring.visible=show_data
	stamina_ring.visible=show_data
	stamina_ring.tint_progress=Color(1,.16,.12,.4+.6*absf(sin(float(Time.get_ticks_msec())*.009))) if energy<25 else Color("#d5f2e6")
func update_hud(new_speed:float,stamina:float,new_rank:int,new_progress:float,time:float)->void:
	speed=new_speed
	energy=clampf(stamina,0,100)
	rank=new_rank
	progress=clampf(new_progress,0,1)
	elapsed=maxf(0,time)
func _draw()->void:
	var w=size.x
	var h=size.y
	if w<300 or h<250:return
	if start_count>0:
		var count=maxi(1,ceili(start_count))
		if count<=3:centered(str(count),w/2,h*.70,148,gold,serif)
		centered("ГАРААНД БЭЛЭН",w/2,h*.78,30,white)
		centered(race_name,w/2,h*.85,18,gold)
		return
	var total=int(elapsed)
	var text="%02d:%02d.%02d"%[total/60,total%60,int(fmod(elapsed,1.0)*100)]
	draw_rect(Rect2(18,19,198,91),Color(.02,.06,.08,.68))
	draw_rect(Rect2(18,19,3,91),gold)
	for q in range(1,4):
		var mx=w*(.25+.125*q)
		draw_line(Vector2(mx,71),Vector2(mx,82),gold,2)
	label("УРАЛДААНЫ ЦАГ",Vector2(38,44),13,gold)
	label(text,Vector2(38,87),34,white,serif)
	centered(race_name,w/2,45,19,white)
	centered("БАЙР: %d / %d   ·   %d%%"%[rank,racers,roundi(display_progress*100)],w/2,65,15,gold)
	var x0=w*.25
	var x1=w*.75
	for t in display_markers:draw_circle(Vector2(lerpf(x0,x1,t),76),4,white)
	draw_circle(Vector2(lerpf(x0,x1,display_progress),76),6,gold)
	centered("%.2f КМ ҮЛДСЭН  ·  %s"%[maxf(0,remaining/1000),weather_name],w/2,100,12,muted)
	if elapsed<split_until:centered(split_text,w/2,126,15,white)
	if not warning.is_empty():centered(warning,w/2,155,19,gold)
	var c=Vector2(w-138,h-140)
	centered("%02d"%roundi(display_speed*3.6),c.x,c.y-7,46,white,serif)
	centered("КМ/Ц",c.x,c.y+13,13,gold)
	var name_text={"Idle":"ЗОГСОО","Walk":"АЛХАА","Trot":"ШОГШОО","Gallop":"ДАВХИЛ"}.get(gait,gait)
	centered(name_text,c.x,c.y+34,13,white)
	centered("ТАМИР  %d%%"%roundi(display_energy),c.x,c.y+58,15,Color("#ff4848") if energy<25 else white)
	label("ШАГАЙ  %d"%tokens,Vector2(38,h-65),18,gold)
	label("ЭРЧ  ×%d"%boost_count,Vector2(38,h-40),14,white)
	var route=PackedVector2Array()
	for i in range(81):
		var t=float(i)/80
		var x=clampf(route_offsets[i],-58,58) if route_offsets.size()==81 else sin(t*TAU)*32
		route.append(Vector2(100+x,h-123-t*135))
	draw_polyline(route,white,2.4,true)
	for t in display_markers:draw_circle(route[clampi(roundi(t*80),0,80)],3,white)
	draw_circle(route[clampi(roundi(display_progress*80),0,80)],5,gold)
	if Input.is_physical_key_pressed(KEY_TAB):
		centered("%d FPS   ·   %d МОРЬ"%[Engine.get_frames_per_second(),racers],w*.5,h-32,17,gold)
	centered("ЗАМЫН ЗУРАГ",100,h-267,12,gold)
