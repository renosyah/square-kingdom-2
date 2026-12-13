extends HBoxContainer

const item_scene = preload("res://assets/user_interface/popup_choose_potrait/item/item.tscn")
const item_faction = preload("res://menus/campaign/user_interface/item_faction.tscn")

onready var list_faction :Array = GlobalCampaign.current_campaign.factions

onready var right_panel = $right_panel
onready var faction_holder = $MarginContainer/option/VBoxContainer/MarginContainer/ScrollContainer/faction_holder

onready var player_color_display = $right_panel/VBoxContainer/VBoxContainer/HBoxContainer2/VBoxContainer/MarginContainer4/player_color_display
onready var player_potrait_display = $right_panel/VBoxContainer/VBoxContainer/HBoxContainer2/VBoxContainer/MarginContainer4/player_color_display/player_potrait_display
onready var edit_faction_name = $right_panel/VBoxContainer/VBoxContainer/HBoxContainer2/VBoxContainer2/HBoxContainer/edit_faction_name

onready var color_btn_temp = $right_panel/VBoxContainer/VBoxContainer/HBoxContainer2/VBoxContainer2/color_btn_temp
onready var color_option_holder = $right_panel/VBoxContainer/VBoxContainer/HBoxContainer2/VBoxContainer2/color_option_holder

onready var coa_holder = $right_panel/VBoxContainer/VBoxContainer/MarginContainer3/ScrollContainer/coa_holder

var selected_faction :FactionData

func _ready():
	right_panel.visible = true
	selected_faction = list_faction[0]
	
	for idx in EntityIndex.player_colors.size() - 1: # exlude last:
		var btn :Button = color_btn_temp.duplicate()
		btn.visible = true
		btn.connect("pressed", self, "_color_btn_pressed", [idx])
		btn.get_child(0).color = EntityIndex.player_colors[idx]
		color_option_holder.add_child(btn)
		
	for idx in CampaignIndex.faction_icons.size():
		var item = item_scene.instance()
		item.image = CampaignIndex.faction_icons[idx]
		item.connect("pressed", self, "_on_icon_press", [idx])
		coa_holder.add_child(item)
		
	_display_factions()
	
func _display_factions():
	for i in faction_holder.get_children():
		faction_holder.remove_child(i)
		i.queue_free()
	
	for i in list_faction:
		var item = item_faction.instance()
		item.faction = i
		item.connect("pressed", self, "_on_faction_selected", [i])
		faction_holder.add_child(item)
		item.selected.visible = (i == selected_faction)
		
func _apply():
	player_color_display.color = EntityIndex.player_colors[selected_faction.faction_color_idx]
	player_potrait_display.texture = CampaignIndex.faction_icons[selected_faction.faction_icon_idx]
	
	if selected_faction.is_player:
		GlobalCampaign.current_campaign.campaign_name = selected_faction.faction_name
		GlobalCampaign.current_campaign.faction_color_idx = selected_faction.faction_color_idx
		GlobalCampaign.current_campaign.faction_icon_idx = selected_faction.faction_icon_idx
		
	_display_factions()
	
func _on_edit_faction_name_text_changed(new_text):
	selected_faction.faction_name = new_text
	_apply()

func _on_button_random_name_pressed():
	edit_faction_name.text = '%s %s' % [RandomNameGenerator.generate_name(), RandomNameGenerator.generate_name()]
	_on_edit_faction_name_text_changed(edit_faction_name.text)
	
func _color_btn_pressed(idx):
	selected_faction.faction_color_idx = idx
	_apply()
	
func _on_icon_press(idx):
	selected_faction.faction_icon_idx = idx
	_apply()
	
func _on_faction_selected(faction :FactionData):
	selected_faction = faction
	edit_faction_name.text = selected_faction.faction_name
	_apply()





