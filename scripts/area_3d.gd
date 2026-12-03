extends Area3D

@export var win_screen: TextureRect
var entered := false

func _on_body_entered(body: Node3D) -> void:
	if not entered:
		entered = true
		win_screen.show()
		var expos_tween := create_tween()
		await expos_tween.tween_property($"../shader/ColorRect2".material, "shader_parameter/exposure", 0.5, 3).from(0).finished
		$"../CanvasLayer/Control/Label".show()
		var tween := create_tween().set_trans(Tween.TRANS_CUBIC)
		tween.tween_property($"../CanvasLayer/Control/Label", "anchor_top", 0.1, 1.2)
