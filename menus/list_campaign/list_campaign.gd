extends MarginContainer

signal new_campaign()
signal load_campaign(data)
signal delete_campaign(idx)

const load_campaign_button = preload("res://menus/list_campaign/item/load_campaign_button.tscn")

onready var grid_container = $VBoxContainer/MarginContainer/ScrollContainer/GridContainer
onready var loaded_saves_buttons = []

func _ready():
	_display_saves()
	
func _display_saves():
	for i in loaded_saves_buttons:
		grid_container.remove_child(i)
		
	loaded_saves_buttons.clear()
	
	var idx = 0
	for i in GlobalCampaign.campaign_saves:
		var data :CampaignMapData = i
		var loaded_maps_edit_button = load_campaign_button.instance()
		loaded_maps_edit_button.data = data
		loaded_maps_edit_button.connect("pressed", self, "_load_campaign_button_pressed")
		loaded_maps_edit_button.connect("delete", self, "_delete_campaign_button_pressed", [idx])
		grid_container.add_child(loaded_maps_edit_button)
		grid_container.move_child(loaded_maps_edit_button, 0)
		loaded_saves_buttons.append(loaded_maps_edit_button)
		idx += 1

func _load_campaign_button_pressed(data:CampaignMapData):
	emit_signal("load_campaign", data)
	
func _delete_campaign_button_pressed(idx :int):
	emit_signal("delete_campaign", idx)

func _on_add_campaign_button_pressed():
	emit_signal("new_campaign")
