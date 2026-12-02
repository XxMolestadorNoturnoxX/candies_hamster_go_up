extends Node3D

var disable: bool
var disable_pos: bool
var curpos: Vector3

func _process(delta: float) -> void:
	if disable: return
	if !get_viewport().get_camera_3d(): return
	if disable_pos:
		curpos = get_viewport().get_camera_3d().global_position
		
	get_viewport().get_camera_3d().global_transform = global_transform
	
	if disable_pos:
		get_viewport().get_camera_3d().global_position = curpos
