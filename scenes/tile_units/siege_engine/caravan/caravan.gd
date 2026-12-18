extends SiegeEngine

onready var animation_state = $AnimationTree.get("parameters/playback")

onready var _supply = $pivot/body/supply
onready var _melee = $pivot/body/melee
onready var _range = $pivot/body/range

func set_display_cargo(t :int):
	_supply.visible = t == 0
	_melee.visible = t == 1
	_range.visible = t == 2

func moving(delta :float):
	.moving(delta)
	
	if not squad:
		return

	if iddle and squad.visible:
		var _not_on_water = not squad.is_on_water()
		var _in_engagement = squad.in_melee_engagement() or squad.in_range_engagement()
		var _is_moving = squad.is_moving() and (not _in_engagement)
		var anim = "walk" if _is_moving and _not_on_water else "iddle"
		if _current_anim_walk != anim:
			_current_anim_walk = anim
			animation_state.travel(_current_anim_walk)

func dead():
	.dead()
	
	set_process(false)
	animation_state.travel("dead")
