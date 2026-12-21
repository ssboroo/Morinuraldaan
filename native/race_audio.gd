extends Node
## Original synthesized Foley and instrumental motifs, no external samples.
const RATE:=22050
var birds_in:=6.0
var sounds:Dictionary={}
var effects:Array[AudioStreamPlayer]=[]
var music:AudioStreamPlayer
var atmosphere:AudioStreamPlayer
var timer:=0.0
var beat:=0
var active:=false
var hoof3d:AudioStreamPlayer3D
var heart3d:AudioStreamPlayer3D
var breath3d:AudioStreamPlayer3D
func make_spatial()->AudioStreamPlayer3D:
	var p=AudioStreamPlayer3D.new()
	p.unit_size=3.0
	p.max_distance=35
	add_child(p)
	return p
func contact(pos:Vector3,speed:float,wet:int)->void:
	if not hoof3d:return
	var key="hoof_snow" if wet==2 else ("hoof_wet" if wet==3 else "hoof")
	if not sounds.has(key):return
	hoof3d.global_position=pos+Vector3(.26 if beat%2 else -.26,0,.52 if beat%4<2 else -.52)
	hoof3d.stream=sounds[key]
	hoof3d.pitch_scale=lerpf(.85,1.20,clampf(speed/15,0,1))*(.96+float(beat%4)*.025)
	hoof3d.volume_db=lerpf(-15,-5,clampf(speed/15,0,1))
	hoof3d.play()
	beat+=1
func fatigue_loop(p:AudioStreamPlayer3D,db:float,pitch:float,dt:float,pos:Vector3)->void:
	if not is_instance_valid(p) or not p.stream:return
	p.global_position=pos
	if db>-59 and not p.playing:p.play()
	p.volume_db=lerpf(p.volume_db,db,1-exp(-dt*3.4))
	p.pitch_scale=lerpf(p.pitch_scale,pitch,1-exp(-dt*4))
	if db<=-59 and p.volume_db<-58 and p.playing:p.stop()

func _ready()->void:
	for name in ["hoof","hoof_snow","hoof_wet","land","impact","jump","pickup","count","go","wind","rain","score","heartbeat","breathing","giingoo","birds"]:
		var file:String="res://audio/"+name+".pcm"
		if not FileAccess.file_exists(file):continue
		var stream:=AudioStreamWAV.new()
		stream.format=AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate=RATE
		stream.stereo=false
		stream.data=FileAccess.get_file_as_bytes(file)
		if name in ["wind","rain","score","heartbeat","breathing"]:
			stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
			stream.loop_begin=0
			stream.loop_end=stream.data.size()/2
		sounds[name]=stream
	for i in range(8):
		var p:=AudioStreamPlayer.new()
		add_child(p)
		effects.append(p)
	music=AudioStreamPlayer.new()
	add_child(music)
	music.volume_db=-19
	if sounds.has("score"):
		music.stream=sounds.score
		music.play()
	atmosphere=AudioStreamPlayer.new()
	add_child(atmosphere)
	atmosphere.volume_db=-24
	hoof3d=make_spatial()
	heart3d=make_spatial()
	breath3d=make_spatial()
	heart3d.volume_db=-60
	breath3d.volume_db=-60
	heart3d.stream=sounds.get("heartbeat")
	breath3d.stream=sounds.get("breathing")
func effect(name:String,db:float=-12.0,pitch:float=1.0)->void:
	if not sounds.has(name) or effects.is_empty():return
	var p:=effects[0]
	for v in effects:
		if not v.playing:
			p=v
			break
	p.stream=sounds[name]
	p.volume_db=db
	p.pitch_scale=pitch
	p.play()
func weather(kind:int)->void:
	var key:="rain" if kind==3 else "wind"
	if not sounds.has(key):return
	if atmosphere.stream!=sounds[key]:
		atmosphere.stream=sounds[key]
		atmosphere.play()
func update(dt:float,speed:float,air:float,wet:int,racing:bool,external_hooves:bool=false,stamina:float=100,pos:Vector3=Vector3.ZERO)->void:
	if not is_instance_valid(atmosphere):return
	birds_in-=dt
	if birds_in<=0:
		birds_in=randf_range(12,24)
		if wet!=3:effect("birds",-25,randf_range(.85,1.13))
	var fatigue=clampf((20.0-stamina)/20.0,0,1)
	fatigue_loop(heart3d,lerpf(-60,-9,fatigue),lerpf(1,1.25,fatigue),dt,pos)
	fatigue_loop(breath3d,lerpf(-60,-6,fatigue),lerpf(.95,1.15,clampf(speed/15,0,1)),dt,pos)
	atmosphere.volume_db=lerpf(atmosphere.volume_db,-30+minf(speed,15)*0.85 if racing else -32,clampf(dt*3,0,1))
	music.volume_db=lerpf(music.volume_db,-25.0 if racing else -16.0,clampf(dt*2,0,1))
	if external_hooves or not racing or speed<0.5 or air>0.02:
		timer=0
		return
	timer-=dt
	if timer<=0:
		var key:="hoof_snow" if wet==2 else ("hoof_wet" if wet==3 else "hoof")
		contact(pos,speed,wet)
		timer=clampf(0.40-speed*0.015,0.14,0.4)*(0.78 if beat%3==0 else 1.0)

func _exit_tree()->void:
	for p in effects:
		if is_instance_valid(p):p.stop()
	if is_instance_valid(music):music.stop()
	if is_instance_valid(atmosphere):atmosphere.stop()
	sounds.clear()
