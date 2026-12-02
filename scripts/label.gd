extends Label



func start():
	anchor_bottom = 1.2
	var arrival_tween := create_tween()
	arrival_tween.set_trans(Tween.TRANS_CUBIC)
	await arrival_tween.tween_property(self, "anchor_bottom", 0.45, 2).finished
	arrival_tween.kill()
	animation()
	
	
	
func animation():
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_loops()
	if visible:
		await tween.tween_property(self, "anchor_bottom", 0.55, 2).finished
		await tween.tween_property(self, "anchor_bottom", 0.45, 2).finished
	else:
		tween.kill()
