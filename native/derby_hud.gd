extends Control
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
func reset_display()->void:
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
var gold:=Color("#e6c681")
var white:=Color("#f5f1e8")
var muted:=Color("#e1dfd1")
var serif:Font=ThemeDB.fallback_font
var sans:Font=ThemeDB.fallback_font
func _ready()->void:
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
func _draw()->void:
	var w:=size.x
	var h:=size.y
	if w<300 or h<250:return
	if start_count>0:
		var count:=maxi(1,ceili(start_count))
		if count<=3:
			centered(str(count),w/2,h*0.70,148,gold,serif)
		centered("ГАРААНД БЭЛЭН",w/2,h*0.78,30,white,serif)
		draw_line(Vector2(w/2-160,h*0.815),Vector2(w/2+160,h*0.815),gold,1.5,true)
		centered(race_name,w/2,h*0.85,18,gold,serif)
		return
	# Premium broadcast plates; all figures remain live race telemetry.
	draw_rect(Rect2(20,20,172,104),Color(0.025,0.055,0.046,0.88))
	draw_rect(Rect2(20,20,172,2),gold)
	if portrait:
		draw_texture_rect(portrait,Rect2(20,136,68,68),false)
		draw_rect(Rect2(20,136,68,68),gold,false,1.0)
	draw_rect(Rect2(w/2-241,12,482,83),Color(0.025,0.055,0.046,0.83))
	draw_rect(Rect2(w/2-241,12,482,2),gold)
	draw_rect(Rect2(w-228,20,205,82),Color(0.025,0.055,0.046,0.88))
	draw_rect(Rect2(w-228,20,205,2),gold)
	draw_rect(Rect2(20,h-104,180,84),Color(0.025,0.055,0.046,0.82))
	draw_rect(Rect2(20,h-104,180,2),gold)
	draw_rect(Rect2(20,h-305,185,190),Color(0.025,0.055,0.046,0.83))
	draw_rect(Rect2(20,h-305,185,2),gold)
	centered("ЗАМЫН ЗУРАГ",112,h-287,12,gold)
	# Broadcast HUD: actual rank, track/time, responsive central tachometer.
	label("%02d"%rank,Vector2(36,78),66+int(rank_flash*4),gold,serif)
	label("/ %02d"%racers,Vector2(132,72),30,white,serif)
	centered("БАЙР",99,102,15,muted,serif)
	draw_line(Vector2(35,111),Vector2(165,111),gold,1.5,true)
	diamond(Vector2(35,111),5,gold)
	diamond(Vector2(165,111),5,gold)
	centered(race_name,w/2,33,24,white,serif)
	var x0:=w/2-215.0
	var x1:=w/2+215.0
	draw_line(Vector2(x0,61),Vector2(x1,61),Color(0,0,0,0.65),5,true)
	draw_line(Vector2(x0,61),Vector2(x1,61),white,2,true)
	draw_line(Vector2(x0,61),Vector2(lerpf(x0,x1,display_progress),61),gold,3,true)
	for t in display_markers:draw_circle(Vector2(lerpf(x0,x1,t),61),3,white)
	for i in range(6):draw_circle(Vector2(lerpf(x0,x1,float(i)/5),61),3,gold if display_progress>=float(i)/5 else muted,false,1.2,true)
	draw_circle(Vector2(lerpf(x0,x1,display_progress),61),5.5,gold)
	centered("%.2f КМ  ·  %s"%[maxf(0,remaining/1000),weather_name],w/2,83,12,muted)
	var total:=int(elapsed)
	var txt:="%02d:%02d.%02d"%[total/60,total%60,int(fmod(elapsed,1.0)*100)]
	label(txt,Vector2(w-38-serif.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x,66),36,white,serif)
	if online: label("● ONLINE",Vector2(w-125,91),12,Color("#94e4ad"))
	if not warning.is_empty():
		var ww:=maxf(180,sans.get_string_size(warning,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+48)
		draw_rect(Rect2(w/2-ww/2,151,ww,35),Color(0.03,0.065,0.05,0.78))
		diamond(Vector2(w/2-ww/2+17,168),8,gold)
		centered(warning,w/2+10,174,16,white)
	var c:=Vector2(w-125,h-121)
	var a0:=deg_to_rad(135.0)
	var a1:=deg_to_rad(405.0)
	var pts:=PackedVector2Array([c])
	for i in range(49):
		var a:=lerpf(a0,a1,float(i)/48)
		pts.append(c+Vector2(cos(a),sin(a))*94)
	draw_colored_polygon(pts,Color(0.018,0.035,0.026,0.78))
	draw_arc(c,94,a0,a1,64,Color(0,0,0,0.8),8,true)
	draw_arc(c,94,a0,a1,64,gold,2,true)
	for i in range(30):
		var a:=lerpf(a0,a1,float(i)/29)
		var v:=Vector2(cos(a),sin(a))
		draw_line(c+v*78,c+v*88,gold if float(i)/29<=display_speed/15.0 else Color("#5b6157"),4,true)
	centered("%02d"%roundi(display_speed*3.6),c.x,c.y+8,54,white,serif)
	centered("КМ/Ц",c.x,c.y+29,13,white)
	var gait_name={"Idle":"ЗОГСОО","Walk":"АЛХАА","Trot":"ШОГШОО","Gallop":"ДАВХИЛ"}.get(gait,gait)
	centered(gait_name,c.x,c.y+52,13,gold)
	var bx:=w/2-153
	var by:=h-53
	draw_rect(Rect2(bx-3,by-3,312,16),Color(0.01,0.04,0.025,0.88))
	draw_rect(Rect2(bx-3,by-3,312,16),gold,false,1.5)
	draw_rect(Rect2(bx,by,306*display_energy/100,10),Color("#42d28e") if display_energy>25 else Color("#e4ad54"))
	centered("ЭРЧ ХҮЧ",w/2,h-23,12,muted)
	diamond(Vector2(bx-13,by+5),7,gold)
	diamond(Vector2(bx+319,by+5),7,gold)
	# Collectibles at lower left; actual route at lower right.
	draw_circle(Vector2(54,h-56),25,Color("#123c74"))
	draw_arc(Vector2(54,h-56),25,0,TAU,40,gold,3,true)
	centered("◆",54,h-48,23,gold)
	label("× %02d"%boost_count,Vector2(89,h-49),25,white,serif)
	label("ШАГАЙ %d"%tokens,Vector2(34,h-20),12,gold)
	var route:=PackedVector2Array()
	for i in range(81):
		var t:=float(i)/80
		var x:float=clampf(route_offsets[i],-70,70) if route_offsets.size()==81 else sin(t*TAU)*40
		route.append(Vector2(112+x,h-132-t*142))
	draw_polyline(route,Color(0,0,0,0.72),7,true)
	draw_polyline(route,white,2.7,true)
	for t in display_markers:draw_circle(route[clampi(roundi(t*80),0,80)],3.5,white)
	var mark:=route[clampi(roundi(display_progress*80),0,80)]
	draw_circle(mark,7,Color("#342716"))
	draw_circle(mark,4.8,gold)
	var end:=route[80]
	for yy in range(3):
		for xx in range(4):draw_rect(Rect2(end+Vector2(xx*4,yy*4-14),Vector2(4,4)),white if (xx+yy)%2==0 else Color("#161616"))
