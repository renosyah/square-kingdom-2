extends MarginContainer

signal pressed
signal delete

var data :CampaignMapData
onready var texture_rect = $Button/TextureRect
onready var label = $Button/VBoxContainer/Label

func _ready():
	label.text = data.campaign_name

func _on_Button_pressed():
	emit_signal("pressed", data)

func _on_delete_pressed():
	emit_signal("delete")
