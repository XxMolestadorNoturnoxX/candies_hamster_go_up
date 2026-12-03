extends Node

@export var markersNode: Node3D
var markers: Array[Node]
@export var times: Array[float] = [3]
@export var still_times: Array[float] = [0]
@export var easings: Array[Tween.EaseType] = [Tween.EASE_IN_OUT]
@export var transes: Array[Tween.TransitionType] = [Tween.TRANS_CUBIC]

var stopper: int = 1
var steps: int = 1


@export var object: Node3D

func _ready() -> void:
	if !object:
		object = get_parent().find_children("*", "AnimatableBody3D")[0] as Node3D
	markers = markersNode.find_children("*", "Marker3D")
	follow_course()

func follow_course():
	if markers.size() <= 0: return
	
	for index in markers.size():
		check_and_patch_all(index)
		await create_tween().tween_property(object, "global_transform", \
							markers[index].global_transform, times[index]) \
							.set_ease(easings[index])\
							.set_trans(transes[index]).finished
		if still_times[index] != 0:
			await get_tree().create_timer(still_times[index]).timeout
	
	restart()

func restart():
	follow_course()

func check_and_patch_all(index: int):
	check_and_patch(times, index) ;print("times")
	check_and_patch(still_times, index) ;print("sti")
	check_and_patch(easings, index) ;print("eas")
	check_and_patch(transes, index) ;print("tran")

func check_and_patch(arraye: Array, index: int):
	#fills with first item
	print(arraye, "tryna put ",  arraye[0], "in der but")
	print("THE SIZE IS FUCKING ", arraye.size(), "AND INDEX IS FUCKING ", index)
	if arraye.is_empty(): return
	
	if arraye.size() <= index: arraye.append(arraye[0]) ;print("put s")
	elif arraye[index] == null: arraye.set(index, arraye[0]) ;print("put n")
	
	
	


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
