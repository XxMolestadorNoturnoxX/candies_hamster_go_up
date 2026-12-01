extends AnimatableBody3D

@export var markers: Array[Marker3D]
@export var speed: Array
@export var stop_time: Vector2
var stopper: int = 1
var steps: int = 1
var index := 0

func _physics_process(delta: float) -> void:
	var marker = markers[index]
	var direction: Vector3 = (marker.position - position).normalized()
	var position += speed.get(index) * direction * delta * stopper
	if position == marker.position:
		index += steps
		if index == 0:
			finish(1, stop_time.y)
		if index == get_child_count() - 1:
			finish(-1, stop_time.x)
			
func finish(num,time):
	steps = num
	stopper = 0
	await get_tree().create_timer(time).timeout
	stopper = 1
