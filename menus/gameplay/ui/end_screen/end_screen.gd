extends MarginContainer

onready var animation_player = $AnimationPlayer
onready var defeat = $MarginContainer/defeat
onready var victory = $MarginContainer/victory
onready var player_icon = $MarginContainer/victory/VBoxContainer/player_icon
onready var player_name = $MarginContainer/victory/VBoxContainer2/MarginContainer2/MarginContainer2/player_name
onready var margin_container = $MarginContainer


func show_screen(win :bool, player :PlayerData):
	defeat.visible = not win
	victory.visible = win
	player_icon.texture = EntityIndex.squad_potraits[player.potrait_idx]
	player_name.text = player.player_name
	margin_container.rect_pivot_offset = get_global_rect().size * 0.5
	animation_player.play("show")
