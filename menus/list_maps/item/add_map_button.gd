extends MarginContainer

signal pressed

onready var button = $Button

func _on_Button_pressed():
	emit_signal("pressed")
