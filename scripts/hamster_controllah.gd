extends CharacterBody3D

class_name Hamster

@onready var camera_pivoty: Node3D = $"camera pivoty"
@onready var camera_pivotx: Node3D = $"camera pivoty/camera pivotx"
@onready var modelo: Node3D = $modelo
#@onready var animation_player: AnimationPlayer = $modelo/AnimationPlayer
@onready var controllah_pivot: Node3D = $"controllah pivot"
@onready var coyote_time: Timer = $Timers/coyoteTime
@onready var jump_grace_time: Timer = $Timers/jumpGraceTime
@onready var falling_death_time: Timer = $Timers/fallingDeathTime
@onready var funny_fall_time: Timer = $Timers/funnyFallTime
@onready var show_press_r: Timer = $Timers/showPressR
@onready var dummy_camera: Node3D = $"camera pivoty/camera pivotx/SpringArm3D/dummy_camera"
@onready var start_auto_turn_time: Timer = $Timers/startAutoTurn
var isFloored: bool
var jumped: bool

@export var sens:=0.1
@export var speed:=10
@export var rotation_speed := 0.1
@export var gravity:=30
@export var jump_velocity:=10
@export var jump_counter_velocity:=1.5
@export var max_vertical_camera_angle:=69
@export var max_falling_speed: float = 25
var input_dir:Vector2=Vector2.ZERO
var target_character_rotation_y:float=0.0


var currentCheckpoint: Marker3D
var candies: int

var isDead: bool
var autoTurn: bool

@export var pauseScreen: Control

func _ready() -> void:
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		autoTurn = false
		start_auto_turn_time.start()
		#rotate_y(deg_to_rad(-event.relative.x*sens))
		var mouseAngleRad = Vector2(deg_to_rad(event.relative.y*sens), deg_to_rad(-event.relative.x*sens))
		camera_pivoty.rotate_y(mouseAngleRad.y)
		controllah_pivot.rotate_y(mouseAngleRad.y)
		camera_pivotx.rotate_x(mouseAngleRad.x)
		var mvca = max_vertical_camera_angle
		camera_pivotx.rotation.x=clamp(camera_pivotx.rotation.x,deg_to_rad(-mvca),deg_to_rad(mvca))
	if Input.is_action_pressed("respawn"):
		respawn()
	if Input.is_action_just_pressed("pause"):
		pauseScreen.show()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().paused = true



func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y-=gravity*delta
		if isFloored:
			isFloored = false
			coyote_time.start()
		if falling_death_time.is_stopped() and not isDead:
			falling_death_time.start()
	else:
		if not isFloored:
			isFloored = true
			falling_death_time.stop()
			jumped = false
			if !jump_grace_time.is_stopped():
				jump()
	
	if jumped and not Input.is_action_pressed("jump") and velocity.y >= jump_counter_velocity:
		velocity.y-=jump_counter_velocity
	
	if !falling_death_time.is_stopped() and velocity.y >= 0:
		falling_death_time.stop()
	
	if Input.is_action_just_pressed("jump"):
		if is_on_floor() or !coyote_time.is_stopped():
			jump()
		else:
			jump_grace_time.start()
	input_dir = Input.get_vector("right", "left", "back", "front")
	input_dir = input_dir.rotated(-controllah_pivot.rotation.y) ##applying pivot
	var direction=(transform.basis*Vector3(input_dir.x,0,input_dir.y)).normalized()
	
	if direction:
		target_character_rotation_y=(Input.get_action_strength("left")-Input.get_action_strength("right"))*2
		target_character_rotation_y=deg_to_rad(target_character_rotation_y*30)
		target_character_rotation_y += controllah_pivot.rotation.y    ##applying pivot
		
		if Input.is_action_pressed("back"):
			#target_character_rotation_y*=0.5
			target_character_rotation_y+=PI
		
		modelo.rotation.y=lerp_angle(modelo.rotation.y,target_character_rotation_y,rotation_speed)
		
		velocity.x=direction.x*speed
		velocity.z=direction.z*speed
	else :
		velocity.x=move_toward(velocity.x,0,speed)
		velocity.z=move_toward(velocity.z,0,speed)
	
	velocity.y = clampf(velocity.y, -max_falling_speed, INF)
	
	move_and_slide()

func jump():
	if jumped: return
	velocity.y=jump_velocity
	jumped = true

func respawn():
	if !currentCheckpoint: return
	velocity = Vector3.ZERO
	global_position = currentCheckpoint.global_position
	#rotation = currentCheckpoint.rotation
	##TODO fazer spawnar olhando pro lugar certo
	dummy_camera.disable_pos = false
	funny_fall_time.stop()
	isDead = false
	$"CanvasLayer/Control/press r".hide()

func _on_falling_death_time_timeout() -> void:
	funny_fall()
	show_press_r.start()
	isDead = true
	

func funny_fall():
	dummy_camera.disable_pos = true
	funny_fall_time.start()

func _on_funny_fall_time_timeout() -> void:
	respawn()
	
func _on_show_press_r_timeout() -> void:
	$"CanvasLayer/Control/press r".show()
	$"CanvasLayer/Control/press r".start()
	

func _on_area_3d_body_entered(body: Node3D) -> void:
	$"../CanvasLayer/Control".show()
	##TODO atenção, vai quebrar no jogo final
