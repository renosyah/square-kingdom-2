extends TextureRect

onready var _team = $team

export var team :int
export var color :Color

# Called when the node enters the scene tree for the first time.
func _ready():
	_team.text = "%s" % team
	self_modulate = color

