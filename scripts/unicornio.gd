extends Node3D

@export var add_scale := 0.1
@export var vidas := 10
@export var canTomarHit: bool = false

@export var seta: Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if Input.is_action_just_pressed("tacar") and canTomarHit:
		tomar_hit()
	if get_tree().get_first_node_in_group("hamster"):
		look_at(get_tree().get_first_node_in_group("hamster").global_position)
	
	if vidas <= 0:
		explodir()

func tomar_hit():
	scale += Vector3(add_scale, add_scale, add_scale)
	vidas -= 1

func explodir():
	hide()
	get_tree().get_first_node_in_group("hamster").invincible = true
	get_tree().get_first_node_in_group("win_area").start()
	var dessat = get_tree().get_first_node_in_group("shader_dessat") as ColorRect
	var recolor_tween := create_tween()
	await recolor_tween.tween_property(dessat.material, "shader_parameter/saturation", 1, 3).finished
	var brightness_tween := create_tween()
	get_tree().get_first_node_in_group("shader_dessat").hide()
	get_tree().get_first_node_in_group("EXPOS").show()
	seta.show()
	await brightness_tween.tween_property(get_tree().get_first_node_in_group("EXPOS").material, "shader_parameter/exposure", 0.4, .69).finished
	var tween := create_tween()
	await tween.tween_property(get_tree().get_first_node_in_group("EXPOS").material, "shader_parameter/exposure", .57, .69).finished
	#get_tree().get_first_node_in_group("EXPOS").material.set("shader_parameter/exposure", .1)
	#get_tree().get_first_node_in_group("EXPOS").material.set("shader_parameter/exposure", .5)
	
	queue_free()
