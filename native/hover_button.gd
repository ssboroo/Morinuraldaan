extends Node
## Attach as a child of any Button; avoids replacing existing game signal connections.
var button:BaseButton
var tween:Tween
var hovered=false
var pressed=false
func bind(b:BaseButton)->void:
	button=b
	b.mouse_entered.connect(func():hovered=true;animate())
	b.mouse_exited.connect(func():hovered=false;pressed=false;animate())
	b.button_down.connect(func():pressed=true;animate())
	b.button_up.connect(func():pressed=false;animate())
func animate()->void:
	if not is_instance_valid(button):return
	button.pivot_offset=button.size*.5
	if tween:tween.kill()
	tween=create_tween().set_parallel(true)
	var target=Vector2.ONE*(.98 if pressed else (1.035 if hovered and not button.disabled else 1.0))
	tween.tween_property(button,"scale",target,.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button,"self_modulate",Color(1.25,1.16,1.03) if hovered and not button.disabled else Color.WHITE,.14)
