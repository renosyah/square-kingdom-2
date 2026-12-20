extends SiegeEngine

onready var animation_state = $AnimationTree.get("parameters/playback")

onready var _supply = $pivot/body/supply
onready var _melee = $pivot/body/melee
onready var _range = $pivot/body/range

func set_display_cargo(t :int):
	_supply.visible = t == 0
	_melee.visible = t == 1
	_range.visible = t == 2

func _on_moving_anim(anim :String):
	._on_moving_anim(anim)
	
	if _current_anim_walk != anim:
		_current_anim_walk = anim
		animation_state.travel(_current_anim_walk)

func dead():
	.dead()
	
	set_process(false)
	animation_state.travel("dead")
