extends Control

signal on_exit

export var exit_label :String = "End battle"
export var exit_confirm_title :String = "End Battle"
export var exit_confirm_desc :String = "You will lose, end it?"

onready var setting_layout = $setting_layout
onready var confirm_popup = $confirm_popup
onready var exit = $MarginContainer/VBoxContainer/exit

func _ready():
	exit.text = exit_label
	confirm_popup.visible = false
	setting_layout.visible = false

func _on_exit_pressed():
	confirm_popup.show_popup(exit_confirm_title, exit_confirm_desc)
	
	confirm_popup.visible = true
	var result = yield(confirm_popup,"confirmed")
	confirm_popup.visible = false
	
	if result:
		emit_signal("on_exit")

func _on_close_pressed():
	visible = false

func _on_setting_pressed():
	setting_layout.visible = true

func _on_setting_layout_close():
	Global.setting_updated()
	Global.save_setting()
	setting_layout.visible = false
