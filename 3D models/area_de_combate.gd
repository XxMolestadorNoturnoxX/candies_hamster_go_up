extends Area3D

@export var label_click: Label

func _on_body_entered(body: Node3D) -> void:
	if body is Hamster:
		var uni = get_tree().get_first_node_in_group("unicornio")
		if uni:
			uni.canTomarHit = true
		label_click.start()
		await get_tree().create_timer(5).timeout
		label_click.hide()


func _on_body_exited(body: Node3D) -> void:
	if body is Hamster:
		var uni = get_tree().get_first_node_in_group("unicornio")
		if uni:
			uni.canTomarHit = false
		label_click.hide()
