extends MarginContainer

var icon
var color

onready var color_rect = $ColorRect
onready var texture_rect = $TextureRect

func _ready():
	color_rect.color = color
	texture_rect.texture = icon
