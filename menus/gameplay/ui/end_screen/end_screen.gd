extends MarginContainer

onready var animation_player = $AnimationPlayer
onready var defeat = $MarginContainer/defeat
onready var victory = $MarginContainer/victory
onready var player_icon = $MarginContainer/victory/VBoxContainer/player_icon
onready var player_name = $MarginContainer/victory/VBoxContainer2/MarginContainer2/MarginContainer2/player_name
onready var margin_container = $MarginContainer

func _ready():
	margin_container.rect_pivot_offset = rect_size * 0.5

func show_screen(win :bool, player :PlayerData):
	defeat.visible = not win
	victory.visible = win
	player_icon.texture = EntityIndex.squad_potraits[player.potrait_idx]
	player_name.text = player.player_name
	animation_player.play("show")
