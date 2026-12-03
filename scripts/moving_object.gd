extends AnimatableBody3D

@export var markers: Array[Marker3D]
@export var times: Array[float]
@export var still_times: Array[float]
var stopper: int = 1
var steps: int = 1

func _process(delta: float) -> void:
	if markers.size() <= 0: return
	
	if 
	
	var tweenzao = create_tween()
	for index in markers.size():
		
		if not still_times.get(index) == null: still_times[index] = still_times[0] 
		
		await tweenzao.tween_property(self, "global_position", \
								markers[index].global_position, times[index]).timeout
		await get_tree().create_timer(still_times[index]).timeout
	
func check_and_fill(arraye: Array, index: float):
	#fills with first item
	if not arraye.get(index): arraye[index] = arraye[0]


	#var marker = markers[index]
	#var direction: Vector3 = (marker.position - position).normalized()
	#position += speed.get(index) * direction * delta * stopper
	#position = position.move_toward(marker.position, speed[index])
	#if position == marker.position:
		#index += steps
		#if index == 0:
			#finish(1, stop_time.y)
		#if index == get_child_count() - 1:
			#finish(-1, stop_time.x)
			
func finish(num,time):
	steps = num
	stopper = 0
	await get_tree().create_timer(time).timeout
	stopper = 1
