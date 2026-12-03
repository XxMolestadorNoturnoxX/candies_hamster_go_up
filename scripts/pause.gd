extends Control

var isRightAfterPausing:=true
var fullscreen := true

func _ready() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if isRightAfterPausing:
		isRightAfterPausing = false
		return
	$"../..".sens = $PanelContainer2/VBoxContainer/sensi/sliderMargin/sensi_slider.value / 500
	$"../..".autoTurnEnabled = $PanelContainer2/VBoxContainer/MarginContainer/PanelContainer/auto_turn.button_pressed
	if $PanelContainer2/VBoxContainer/MarginContainer2/PanelContainer/fullscreen.button_pressed and fullscreen == false:
		fullscreen = true
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	if $PanelContainer2/VBoxContainer/MarginContainer2/PanelContainer/fullscreen.button_pressed == false and fullscreen == true:
		fullscreen = false
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		
		
	
	if visible and Input.is_action_just_pressed("pause"):
		unpause()



func _on_exit_button_up() -> void:
	get_tree().quit()


func unpause() -> void:
		hide()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_tree().paused = false
		isRightAfterPausing = true
