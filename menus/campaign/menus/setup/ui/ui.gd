extends Control

signal back
signal generate
signal create

onready var dragable_item = $CanvasLayer/Control/dragable_item

onready var movable_camera_ui = $CanvasLayer/Control/movable_camera_ui
onready var next = $CanvasLayer/Control/VBoxContainer/MarginContainer/HBoxContainer/next
onready var save_button = $CanvasLayer/Control/VBoxContainer/MarginContainer/HBoxContainer/HBoxContainer

# map setup
onready var campaign_map_setup = $CanvasLayer/Control/VBoxContainer/campaign_map_setup
onready var movable_camera_minimap = campaign_map_setup.movable_camera_minimap
onready var minimap = campaign_map_setup.minimap

# squad pool
onready var squad_pool_setup = $CanvasLayer/Control/VBoxContainer/squad_pool_setup

# faction
onready var faction_setup = $CanvasLayer/Control/VBoxContainer/faction_setup


onready var current_menu = -1
onready var menus = [
	$CanvasLayer/Control/VBoxContainer/squad_pool_setup,
	$CanvasLayer/Control/VBoxContainer/faction_setup,
	$CanvasLayer/Control/VBoxContainer/campaign_map_setup,
]

func _ready():
	squad_pool_setup.dragable_item = dragable_item
	save_button.visible = false
	_on_next_pressed() # -1 to 0
	
func _hide_menus():
	for i in menus:
		i.visible = false
		
func _on_back_pressed():
	emit_signal("back")

func _on_next_pressed():
	_hide_menus()
	current_menu += 1
	menus[current_menu].visible = true
	
	save_button.visible = current_menu == (menus.size() - 1)
	next.visible = not save_button.visible
	
func _on_save_pressed():
	emit_signal("create")

func _on_campaign_map_setup_generate():
	emit_signal("generate")
