extends Label

var goin_up: bool
var arrival_posy: float
@export var offset: float
var isBobbin: bool

@export var nobobbin: bool = false

func start():
	get_parent().anchor_bottom = 1.1
	print("lets fucking")
	var arrival_tween := create_tween()
	arrival_tween.set_trans(Tween.TRANS_CUBIC)
	await arrival_tween.tween_property(get_parent(), "anchor_bottom", 0.45, 2).finished
	arrival_tween.kill()
	arrival_posy = position.y
	print("see")
	if not nobobbin: $AnimationPlayer.play("move press r")
	isBobbin = true

func _process(delta: float) -> void:
	if nobobbin: return
	if not visible:
		$AnimationPlayer.stop()
		isBobbin = false
	
	if isBobbin:
		position.y = arrival_posy + offset
		print("arrivalposy = ", arrival_posy)
	
