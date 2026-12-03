extends Node3D

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is Hamster and visible:
		body.currentCheckpoint = $Marker3D
		await create_tween().tween_property($OmniLight3D, "light_energy", 0, .3)\
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).finished
		hide()
