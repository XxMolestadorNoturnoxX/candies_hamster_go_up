extends Control

var isRightAfterPausing:=true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if isRightAfterPausing:
		isRightAfterPausing = false
		return
	
	if visible and Input.is_action_just_pressed("pause"):
		hide()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_tree().paused = false
		isRightAfterPausing = true
