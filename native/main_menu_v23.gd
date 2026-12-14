extends Control
## Buttons are live game controls passed by the host. Containers remain fixed;
## staggered motion affects only the children, so layout is stable.
var stagger_tweens:Array[Tween]=[]
func stagger(buttons:Array[Button],order:Array)->void:
	for t in stagger_tweens:
		if t and t.is_valid():t.kill()
	stagger_tweens.clear()
	for i in range(order.size()):
		var b=buttons[order[i]]
		b.position.x=-55
		b.modulate.a=0
		var t=create_tween().set_parallel(true)
		t.tween_property(b,"position:x",0.0,.30).set_delay(i*.045).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		t.tween_property(b,"modulate:a",1.0,.24).set_delay(i*.045)
		stagger_tweens.append(t)
