extends MarginContainer

signal pressed
signal delete

var data :CampaignData
onready var label = $Button/VBoxContainer/Label
onready var bg = $Button/bg
onready var icon = $Button/bg/icon

func _ready():
	bg.color = EntityIndex.player_colors[data.faction_color_idx]
	icon.texture = CampaignIndex.faction_icons[data.faction_icon_idx]
	label.text = data.campaign_name

func _on_Button_pressed():
	emit_signal("pressed", data)

func _on_delete_pressed():
	emit_signal("delete")
