extends Control
const Heritage=preload("res://heritage_theme.gd")
const Hover=preload("res://hover_button.gd")
signal retry
signal back
signal replay
var rows:VBoxContainer
var heading:Label
var sub:Label
var retry_button:Button
var replay_button:Button
var root_box:Control
var saved_scale=1.0
var slowed=false
var generation=0
func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	theme=Heritage.create()
	var dim=ColorRect.new()
	dim.color=Color(0,0,0,.38)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center=CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	root_box=Control.new()
	root_box.custom_minimum_size=Vector2(850,600)
	center.add_child(root_box)
	var glass=Heritage.glass(.87)
	glass.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_box.add_child(glass)
	var margin=MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+side,24)
	root_box.add_child(margin)
	var col=VBoxContainer.new()
	col.add_theme_constant_override("separation",9)
	margin.add_child(col)
	heading=Label.new()
	heading.add_theme_font_size_override("font_size",32)
	heading.add_theme_color_override("font_color",Heritage.GOLD)
	col.add_child(heading)
	sub=Label.new()
	sub.add_theme_color_override("font_color",Heritage.MUTED)
	sub.add_theme_font_size_override("font_size",15)
	col.add_child(sub)
	col.add_child(make_row(["БАЙР","МОРЬ","ХУГАЦАА","ШАГНАЛ"],true,false))
	var scroll=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(0,345)
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	rows=VBoxContainer.new()
	rows.add_theme_constant_override("separation",3)
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	var controls=HBoxContainer.new()
	controls.add_theme_constant_override("separation",10)
	col.add_child(controls)
	retry_button=make_button("ДАХИН УРАЛДАХ",func():restore_time();retry.emit())
	controls.add_child(retry_button)
	replay_button=make_button("ДАХИН ҮЗЭХ",func():restore_time();replay.emit())
	controls.add_child(replay_button)
	controls.add_child(make_button("ҮНДСЭН ЦЭС",func():restore_time();back.emit()))
	hide()
func make_button(text:String,action:Callable)->Button:
	var b=Button.new()
	b.text=text
	b.custom_minimum_size=Vector2(200,46)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	var a=Hover.new()
	b.add_child(a)
	a.bind(b)
	return b
func make_row(values:Array,header:bool,me:bool)->PanelContainer:
	var p=PanelContainer.new()
	p.custom_minimum_size.y=37
	p.add_theme_stylebox_override("panel",Heritage.style(Color(.03,.22,.23,.97) if me else Color(.018,.085,.115,.93),Heritage.GOLD if me else Color(.4,.44,.5,.25)))
	var h=HBoxContainer.new()
	p.add_child(h)
	for i in range(values.size()):
		var l=Label.new()
		l.text=str(values[i])
		l.custom_minimum_size.x=[75,320,160,135][i]
		l.add_theme_font_size_override("font_size",14 if header else 16)
		l.add_theme_color_override("font_color",Color("#70f5db") if me else (Heritage.GOLD if header else Heritage.WHITE))
		if i==1:l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		h.add_child(l)
	return p
func present(data:Array,title:String,detail:String,next_title:String,can_retry:bool,can_replay:bool,slow:bool)->void:
	restore_time()
	generation+=1
	var this_generation=generation
	for n in rows.get_children():
		rows.remove_child(n)
		n.queue_free()
	for row in data:
		rows.add_child(make_row([row.rank,row.name,row.time,row.reward],false,row.get("me",false)))
	heading.text=title
	sub.text=detail
	retry_button.text=next_title
	retry_button.disabled=not can_retry
	replay_button.visible=can_replay
	show()
	modulate.a=0
	var t=create_tween()
	t.tween_property(self,"modulate:a",1.0,.25)
	if slow and DisplayServer.get_name()!="headless":
		saved_scale=Engine.time_scale
		Engine.time_scale=.35
		slowed=true
		t.set_speed_scale(1/.35)
		await get_tree().create_timer(.8,true,false,true).timeout
		if generation==this_generation:restore_time()
func restore_time()->void:
	if slowed:
		Engine.time_scale=saved_scale
		slowed=false
func dismiss()->void:
	generation+=1
	restore_time()
	hide()
func _exit_tree()->void:
	restore_time()
