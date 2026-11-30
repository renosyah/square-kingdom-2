extends Spatial
class_name BaseTile

var biom :int

func _ready():
	set_process(false)
	set_physics_process(false)

func set_visibility(visible :bool):
	pass
