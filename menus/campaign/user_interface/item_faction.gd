extends MarginContainer

signal pressed

var faction :FactionData

onready var color = $MarginContainer/color
onready var icon = $MarginContainer/HBoxContainer/icon
onready var label = $MarginContainer/HBoxContainer/ColorRect2/CenterContainer/Label
onready var selected = $selected

func _ready():
	color.color = EntityIndex.player_colors[faction.faction_color_idx]
	icon.texture = CampaignIndex.faction_icons[faction.faction_icon_idx]
	label.text = faction.faction_name
	
func _on_Button_pressed():
	emit_signal("pressed")
