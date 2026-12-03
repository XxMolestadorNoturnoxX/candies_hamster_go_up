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
@export var autoTurnEnabled:=true


@export var defaultCameraX:=.6
@export var mouseMovementToleranceForAutoTurn:=20.
@export_range(0, 1) var autoTurnSpeed:=.04
@export var autoTurnTimeMultAfterKeyCam:=.3
@export var keyCamSpeed:= .05

@export var pushHasmter:= Vector3(5, 0, 0)
@export var pushFlooredHasmter:= Vector3(20, 0, 0)

#@export var turnAroundSpeed:=.5

@export var pauseScreen: Control

@export var hamster_physics: PackedScene

var invincible: bool

var current_ham_phy: RigidBody3D
var autoturndefaultwaititme

@export var testing_spawnpoint: Marker3D

func _ready() -> void:
	if testing_spawnpoint: global_position = testing_spawnpoint.global_position
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	autoturndefaultwaititme = start_auto_turn_time.wait_time

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if event.relative.length() > mouseMovementToleranceForAutoTurn:
			halt_auto_turn()
		#rotate_y(deg_to_rad(-event.relative.x*sens))
		var mouseAngleRad = Vector2(deg_to_rad(-event.relative.y*sens), deg_to_rad(-event.relative.x*sens))
		move_camera_by_rad(mouseAngleRad)
		#start_auto_turn_time.start()
		#print("MOOVED MOUS")
	if Input.is_action_pressed("respawn"):
		respawn()
	if Input.is_action_just_pressed("pause"):
		pauseScreen.show()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().paused = true
	
	if isDead: return
	
	if Input.is_action_just_pressed("ragdoll"):
		ragdoll()
	if Input.is_action_just_pressed("tacar"):
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED


func move_camera_by_rad(radians: Vector2):
	camera_pivoty.rotate_y(radians.y)
	camera_pivotx.rotate_x(radians.x)
	handle_camera()


func point_camera_y_at_dir(vector: Vector3):
	
	vector = vector.normalized()
	vector.y = 0
	
	camera_pivotx.rotation.x = lerp_angle(camera_pivotx.rotation.x, defaultCameraX, autoTurnSpeed)
	
	var curdir = -(get_viewport().get_camera_3d().global_position - global_position).normalized()
	curdir.y = 0
	#print(vector + curdir)
	if (vector + curdir).length() < .5:
		return
	
	if vector.length() > .1:
		var cpyr := camera_pivoty.rotation
		#var cpxr := camera_pivotx.rotation
		camera_pivoty.look_at(global_position+vector)
		var targetrot = camera_pivoty.rotation
		camera_pivoty.rotation = cpyr
		camera_pivoty.rotation.y = lerp_angle(camera_pivoty.rotation.y, targetrot.y, autoTurnSpeed)
		#camera_pivoty.rotation = Vector3(cpyr.x, camera_pivoty.rotation.y+PI, cpyr.z)
		#camera_pivotx.look_at(vector)
		#camera_pivotx.rotation = Vector3(-camera_pivotx.rotation.x, cpxr.y, cpxr.z)
		#print("pointed cam to vector ",vector)
	handle_camera()

func handle_camera():
	controllah_pivot.rotation.y = camera_pivoty.rotation.y+PI
	var mvca = max_vertical_camera_angle
	camera_pivotx.rotation.x=clamp(camera_pivotx.rotation.x,deg_to_rad(-mvca),deg_to_rad(mvca))

func _physics_process(delta: float) -> void:
	handle_key_cam()
	if isDead: return
	handle_floored(delta)
	handle_jump()
	handle_movement()
	handle_auto_turn()
	handle_shadow()

func handle_shadow():
	$sombra.global_position = $RayCast3D.get_collision_point()

func handle_floored(delta: float):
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
	
	if !falling_death_time.is_stopped() and velocity.y >= 0:
		falling_death_time.stop()

func handle_movement():
	input_dir = Input.get_vector("right", "left", "back", "front")
	input_dir = input_dir.rotated(-controllah_pivot.rotation.y) ##applying pivot
	var direction=(transform.basis*Vector3(input_dir.x,0,input_dir.y)).normalized()
	
	if direction:
		target_character_rotation_y=(Input.get_action_strength("left")-Input.get_action_strength("right"))*2
		target_character_rotation_y=deg_to_rad(target_character_rotation_y*30)
		target_character_rotation_y += controllah_pivot.rotation.y    ##applying pivot
		
		if Input.is_action_pressed("back"):
			#target_character_rotation_y*=0.5
			target_character_rotation_y += PI
		
		#if Input.is_action_just_pressed("back"):
			#create_tween().tween_property(camera_pivoty, "rotation:y", \
				#camera_pivoty.rotation.y+PI, turnAroundSpeed)
		
		modelo.rotation.y=lerp_angle(modelo.rotation.y,target_character_rotation_y,rotation_speed)
		
		velocity.x=direction.x*speed
		velocity.z=direction.z*speed
	else :
		velocity.x=move_toward(velocity.x,0,speed)
		velocity.z=move_toward(velocity.z,0,speed)
	
	velocity.y = clampf(velocity.y, -max_falling_speed, INF)
	
	move_and_slide()

func handle_jump():
	if jumped and not Input.is_action_pressed("jump") and velocity.y >= jump_counter_velocity:
		velocity.y-=jump_counter_velocity
	
	if Input.is_action_just_pressed("jump"):
		if is_on_floor() or !coyote_time.is_stopped():
			jump()
		else:
			jump_grace_time.start()

func handle_auto_turn():
	if not autoTurn: return
	var direction = velocity.normalized()	
	point_camera_y_at_dir(direction)

func jump():
	if jumped: return
	velocity.y=jump_velocity
	jumped = true

func handle_key_cam():
	var keyCam := Vector2(Input.get_axis("camera_down", "camera_up"), \
							-Input.get_axis("camera_left", "camera_right"))*keyCamSpeed
	if keyCam.length() > .03:
		halt_auto_turn(autoTurnTimeMultAfterKeyCam)
	move_camera_by_rad(keyCam)

func halt_auto_turn(multiplier: float = 1):
	autoTurn = false
	start_auto_turn_time.start(autoturndefaultwaititme*multiplier)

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
	show_press_r.stop()
	if current_ham_phy != null: current_ham_phy.queue_free()
	show()

func _on_falling_death_time_timeout() -> void:
	if invincible: return
	ragdoll()

func ragdoll():
	if isDead: return
	funny_fall()
	show_press_r.start()
	die()

func die():
	isDead = true
	hide()
	spawn_ragdoll()

func spawn_ragdoll():
	current_ham_phy = hamster_physics.instantiate()
	current_ham_phy.linear_velocity = velocity
	current_ham_phy.global_transform = modelo.global_transform
	get_parent().add_child(current_ham_phy)
	if isFloored:
		current_ham_phy.angular_velocity = pushFlooredHasmter.rotated(Vector3.UP, current_ham_phy.rotation.y)
	else:
		current_ham_phy.angular_velocity = pushHasmter.rotated(Vector3.UP, current_ham_phy.rotation.y)
	#if isFloored:
		#await current_ham_phy.ready
		#current_ham_phy.apply_force(pushFlooredHasmter, current_ham_phy.center_of_mass)



func funny_fall():
	dummy_camera.disable_pos = true
	funny_fall_time.start()

func _on_funny_fall_time_timeout() -> void:
	respawn()
	
func _on_show_press_r_timeout() -> void:
	$"CanvasLayer/Control/press r".show()
	$"CanvasLayer/Control/press r".start()
	




func _on_start_auto_turn_timeout() -> void:
	if autoTurnEnabled:
		autoTurn = true
