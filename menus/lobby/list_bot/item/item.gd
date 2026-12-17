extends MarginContainer

signal pressed

var player :PlayerData
var squads :Array

onready var color = $MarginContainer/color
onready var player_icon = $MarginContainer/HBoxContainer/VBoxContainer/player_icon
onready var player_name = $MarginContainer/HBoxContainer/VBoxContainer/CenterContainer/player_name
onready var squads_holder = $MarginContainer/HBoxContainer/MarginContainer/VBoxContainer2/MarginContainer/squads_holder

func _ready():
	player_name.text = player.player_name
	player_icon.texture = EntityIndex.squad_potraits[player.potrait_idx]
	color.color = EntityIndex.player_colors[player.color_idx]

	for i in squads:
		var data :SquadData = Global.current_squads[i]
		var card = preload("res://assets/user_interface/squad_card/squad_card.tscn").instance()
		card.data = data
		squads_holder.add_child(card)

func _on_Button_pressed():
	emit_signal("pressed")
