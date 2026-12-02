extends Tile2D

const dark_color = Color(0.470588, 0.470588, 0.470588)

onready var sprite = $Sprite

func _ready():
	match (biom):
		0:
			sprite.color = Color(0.031373, 0.407843, 0)
		1:
			sprite.color = Color(0.635294, 0.403922, 0)
		2:
			sprite.color = Color(0.592157, 0.592157, 0.592157)

func set_visibility(visible :bool):
	sprite.modulate = Color.white if visible else dark_color
