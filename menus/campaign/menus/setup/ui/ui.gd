extends Control

signal back
signal generate
signal create

onready var movable_camera_ui = $CanvasLayer/Control/movable_camera_ui
onready var movable_camera_minimap =  $CanvasLayer/Control/VBoxContainer/HBoxContainer/VBoxContainer/MarginContainer/VBoxContainer/minimap/movable_camera_minimap
onready var minimap = $CanvasLayer/Control/VBoxContainer/HBoxContainer/VBoxContainer/MarginContainer/VBoxContainer/minimap

onready var edit_seed = $CanvasLayer/Control/VBoxContainer/HBoxContainer/MarginContainer/map_option/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/HBoxContainer/edit_seed
onready var oct_label = $CanvasLayer/Control/VBoxContainer/HBoxContainer/MarginContainer/map_option/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/VBoxContainer/MarginContainer/HBoxContainer/oct_label

onready var period_slider = $CanvasLayer/Control/VBoxContainer/HBoxContainer/MarginContainer/map_option/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/VBoxContainer2/MarginContainer/HBoxContainer/period_slider
onready var period_label = $CanvasLayer/Control/VBoxContainer/HBoxContainer/MarginContainer/map_option/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/VBoxContainer2/MarginContainer/HBoxContainer/period_label

onready var persistence_slider = $CanvasLayer/Control/VBoxContainer/HBoxContainer/MarginContainer/map_option/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/VBoxContainer3/MarginContainer/HBoxContainer/persistence_slider
onready var persistence_label = $CanvasLayer/Control/VBoxContainer/HBoxContainer/MarginContainer/map_option/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/VBoxContainer3/MarginContainer/HBoxContainer/persistence_label

onready var lacunarity_slider = $CanvasLayer/Control/VBoxContainer/HBoxContainer/MarginContainer/map_option/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/VBoxContainer4/MarginContainer/HBoxContainer/lacunarity_slider
onready var lacunarity_label = $CanvasLayer/Control/VBoxContainer/HBoxContainer/MarginContainer/map_option/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/VBoxContainer4/MarginContainer/HBoxContainer/lacunarity_label


func _ready():
	minimap.set_color(Color(0.207843, 0.207843, 0.207843))
	edit_seed.text = "%s" % GlobalCampaign.map_seed

func _on_back_pressed():
	emit_signal("back")

func _on_next_pressed():
	pass
	
func _on_generate_map_pressed():
	GlobalCampaign.map_seed = int(edit_seed.text)
	emit_signal("generate")

func _on_button_random_seed_pressed():
	edit_seed.text = "%s" % int(rand_range(-100, 100))

func _on_oct_slider_value_changed(value):
	GlobalCampaign.noise.octaves = int(value)
	oct_label.text = "%s" % int(value)

func _on_period_slider_value_changed(value):
	GlobalCampaign.noise.period = value
	period_label.text = "%s" % value

func _on_persistence_slider_value_changed(value):
	GlobalCampaign.noise.persistence = value
	persistence_label.text = "%s" % value

func _on_lacunarity_slider_value_changed(value):
	GlobalCampaign.noise.lacunarity = value
	lacunarity_label.text = "%s" % value

func _on_save_pressed():
	emit_signal("create")
