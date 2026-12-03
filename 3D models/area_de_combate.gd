extends Area3D



func _on_body_entered(body: Node3D) -> void:
	if body is Hamster:
		get_tree().get_first_node_in_group("unicornio").canTomarHit = true


func _on_body_exited(body: Node3D) -> void:
	if body is Hamster:
		get_tree().get_first_node_in_group("unicornio").canTomarHit = false
