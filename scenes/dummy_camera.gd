extends Node3D

var disable: bool

func _process(delta: float) -> void:
	if disable: return
	if !get_viewport().get_camera_3d(): return
	get_viewport().get_camera_3d().global_transform = global_transform
