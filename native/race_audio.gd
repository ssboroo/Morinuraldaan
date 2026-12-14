extends Node
## Original synthesized Foley and instrumental motifs, no external samples.
const RATE:=22050
var sounds:Dictionary={}
var effects:Array[AudioStreamPlayer]=[]
var music:AudioStreamPlayer
var atmosphere:AudioStreamPlayer
var timer:=0.0
var beat:=0
var active:=false
func _ready()->void:
	for name in ["hoof","hoof_snow","hoof_wet","land","impact","jump","pickup","count","go","wind","rain","score"]:
		var file:String="res://audio/"+name+".pcm"
		if not FileAccess.file_exists(file):continue
		var stream:=AudioStreamWAV.new()
		stream.format=AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate=RATE
		stream.stereo=false
		stream.data=FileAccess.get_file_as_bytes(file)
		if name in ["wind","rain","score"]:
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
func update(dt:float,speed:float,air:float,wet:int,racing:bool,external_hooves:bool=false)->void:
	if not is_instance_valid(atmosphere):return
	atmosphere.volume_db=lerpf(atmosphere.volume_db,-30+minf(speed,15)*0.85 if racing else -32,clampf(dt*3,0,1))
	music.volume_db=lerpf(music.volume_db,-25.0 if racing else -16.0,clampf(dt*2,0,1))
	if external_hooves or not racing or speed<0.5 or air>0.02:
		timer=0
		return
	timer-=dt
	if timer<=0:
		var key:="hoof_snow" if wet==2 else ("hoof_wet" if wet==3 else "hoof")
		effect(key,-14.0+speed*0.29,0.90+float(beat%4)*0.075)
		beat+=1
		timer=clampf(0.40-speed*0.015,0.14,0.4)*(0.78 if beat%3==0 else 1.0)

func _exit_tree()->void:
	for p in effects:
		if is_instance_valid(p):p.stop()
	if is_instance_valid(music):music.stop()
	if is_instance_valid(atmosphere):atmosphere.stop()
	sounds.clear()
