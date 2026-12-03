extends Node3D

@export var add_scale := 0.1
@export var vidas := 10

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if Input.is_action_just_pressed("tacar"):
		tomar_hit()
	
	if vidas <= 0:
		explodir()

func tomar_hit():
	scale += Vector3(add_scale, add_scale, add_scale)
	vidas -= 1

func explodir():
	hide()
	var dessat = get_tree().get_nodes_in_group("shader_dessat")[0] as ColorRect
	var recolor_tween := create_tween()
	await recolor_tween.tween_property(dessat.material, "shader_parameter/saturation", 1, 4).finished
	var brightness_tween := create_tween()
	$"../shader/ColorRect".hide()
	$"../shader/ColorRect2".show()
	await brightness_tween.tween_property($"../shader/ColorRect2".material, "shader_parameter/exposure", 0.37, 4).finished
	var tween := create_tween()
	await tween.tween_property($"../shader/ColorRect2".material, "shader_parameter/exposure", 0.5, 6).finished
	queue_free()
