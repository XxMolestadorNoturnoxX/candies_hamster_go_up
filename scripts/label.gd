extends Label


func _ready() -> void:
	var arrival_tween := create_tween()
	arrival_tween.set_trans(Tween.TRANS_CUBIC)
	await arrival_tween.tween_property(self, "anchor_bottom", 0.45, 2).finished
	animation()
	
	
	
func animation():
	var tween = create_tween()
	tween.set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "anchor_bottom", 0.55, 2)
	tween.tween_property(self, "anchor_bottom", 0.45, 2)
