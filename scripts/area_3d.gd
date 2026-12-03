extends Area3D

@export var win_screen: Control
var entered := false

func start():
	show()
	$CollisionShape3D.disabled = false

func _on_body_entered(body: Node3D) -> void:
	if not entered:
		entered = true
		win_screen.show()
		var expos_tween := create_tween()
		await expos_tween.tween_property(get_tree().get_first_node_in_group("EXPOS").material, "shader_parameter/exposure", 0.5, 3).from(0).finished
		var tween := create_tween().set_trans(Tween.TRANS_CUBIC)
		tween.tween_property($"../win_screen/Control/Label", "anchor_top", 0.1, 1.2)
