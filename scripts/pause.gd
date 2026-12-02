extends Control



func _on_play_button_up() -> void:
	hide()
	get_tree().paused = false


func _on_exit_button_up() -> void:
	get_tree().quit()
