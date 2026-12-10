extends Control

signal reset_camera
signal exit

onready var movable_camera_ui = $CanvasLayer/Control/movable_camera_ui
onready var movable_camera_minimap = $CanvasLayer/Control/HBoxContainer/MarginContainer2/HBoxContainer/VBoxContainer/minimap/movable_camera_minimap
onready var minimap = $CanvasLayer/Control/HBoxContainer/MarginContainer2/HBoxContainer/VBoxContainer/minimap
onready var cam_rot_l = $CanvasLayer/Control/HBoxContainer/MarginContainer2/HBoxContainer/VBoxContainer/HBoxContainer/cam_rot_l
onready var cam_rot_r = $CanvasLayer/Control/HBoxContainer/MarginContainer2/HBoxContainer/VBoxContainer/HBoxContainer/cam_rot_r
onready var dialog_menu = $CanvasLayer/Control/dialog_menu

func _ready():
	dialog_menu.visible = false

func _on_cam_rot_reset_pressed():
	emit_signal("reset_camera")

func _on_back_pressed():
	dialog_menu.visible = true

func _on_dialog_menu_on_exit():
	emit_signal("exit")

func _on_minimap_on_minimap_ready():
	for tile in minimap.get_tiles_instances():
		tile.set_visibility(false)
