extends Area3D

@export var win_screen: Control

func _on_body_entered(body: Node3D) -> void:
	win_screen.show()
	print("show?????????????")
	##TODO atenção, vai quebrar no jogo final
