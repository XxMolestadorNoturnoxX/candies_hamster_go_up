extends CharacterBody3D
@onready var camera_pivoty: Node3D = $"camera pivoty"
@onready var camera_pivotx: Node3D = $"camera pivoty/camera pivotx"
@onready var modelo: Node3D = $modelo
#@onready var animation_player: AnimationPlayer = $modelo/AnimationPlayer
@onready var controllah_pivot: Node3D = $"controllah pivot"
@onready var coyote_time: Timer = $coyotetime
@onready var jump_grace: Timer = $jumpgrace

var isFloored: bool
var jumped: bool

@export var sens:=0.1
@export var speed:=10
@export var rotation_speed := 0.1
@export var gravity:=30
@export var jump_velocity:=10
var input_dir:Vector2=Vector2.ZERO
var target_character_rotation_y:float=0.0
func _ready() -> void:
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		#rotate_y(deg_to_rad(-event.relative.x*sens))
		var mouseAngleRad = Vector2(deg_to_rad(event.relative.y*sens), deg_to_rad(-event.relative.x*sens))
		camera_pivoty.rotate_y(mouseAngleRad.y)
		controllah_pivot.rotate_y(mouseAngleRad.y)
		camera_pivotx.rotate_x(mouseAngleRad.x)
		#var rotationn := Basis.from_euler(Vector3(deg_to_rad(-event.relative.x), deg_to_rad(event.relative.y), 0.0)) # default order is YXZ, see docs
		#camera_pivot.basis *= rotationn
		camera_pivotx.rotation.x=clamp(camera_pivotx.rotation.x,deg_to_rad(-20),deg_to_rad(20))


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y-=gravity*delta
		if isFloored:
			isFloored = false
			coyote_time.start()
	else:
		if not isFloored:
			isFloored = true
			jumped = false
			if !jump_grace.is_stopped():
				jump()
	
	if Input.is_action_just_pressed("jump"):
		if is_on_floor() or !coyote_time.is_stopped():
			jump()
		else:
			jump_grace.start()
	var input_dir=Input.get_vector("right", "left", "back", "front")
	input_dir = input_dir.rotated(-controllah_pivot.rotation.y) ##applying pivot
	var direction=(transform.basis*Vector3(input_dir.x,0,input_dir.y)).normalized()
	
	if direction:
		target_character_rotation_y=(Input.get_action_strength("left")-Input.get_action_strength("right"))
		#if Input.is_action_pressed(&"walk-back") or Input.is_action_pressed(&"walk-front"):
			#target_character_rotation_y*=0.5
			#animation_player.play(&"walk")
		#if target_character_rotation_y!=0:
			#animation_player.play(&"walk")
		#elif input_dir.x==0 and input_dir.y==0:
			#animation_player.play(&"idle")
		target_character_rotation_y=deg_to_rad(target_character_rotation_y*30)
		target_character_rotation_y += controllah_pivot.rotation.y    ##applying pivot
		modelo.rotation.y=lerp_angle(modelo.rotation.y,target_character_rotation_y,rotation_speed)
		
		velocity.x=direction.x*speed
		velocity.z=direction.z*speed
	else :
		velocity.x=move_toward(velocity.x,0,speed)
		velocity.z=move_toward(velocity.z,0,speed)
	move_and_slide()

func jump():
	if jumped: return
	velocity.y=jump_velocity
	jumped = true
