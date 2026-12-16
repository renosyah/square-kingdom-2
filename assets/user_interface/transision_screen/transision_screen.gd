extends CanvasLayer

onready var _animation_player = $AnimationPlayer
onready var _texture_rect = $transision_screen/TextureRect
onready var _progress_bar = $transision_screen/Control/VBoxContainer/MarginContainer/MarginContainer/ProgressBar
onready var _progress = $transision_screen/Control/VBoxContainer
onready var _loading = $transision_screen/Control/loading
onready var _text_progress = $transision_screen/Control/VBoxContainer/MarginContainer/MarginContainer/text_progress

const bgs = [
	preload("res://assets/background/splash.png"),#0
	preload("res://assets/background/siege_1.png"),#1
	preload("res://assets/background/siege_2.png"),#2
	preload("res://assets/background/siege_3.png"),#3
	preload("res://assets/background/siege_4.png"),#4
	preload("res://assets/background/siege_5.png"),#5
	preload("res://assets/background/siege_6.png"),#6
	preload("res://assets/background/victory.png"),#7
	preload("res://assets/background/lost.png"),#8

]

var _has_session :bool = false

func _ready():
	use_progress(false)

func use_progress(v :bool):
	_loading.visible = not v
	_progress.visible = v

func update_progress(v: int, total: int) -> void:
	_progress_bar.max_value = float(total)
	_progress_bar.value = float(v)

	if total <= 0:
		_text_progress.text = "0%"
		return

	var pct := (float(v) / float(total)) * 100.0
	_text_progress.text = "%d%%" % int(round(pct))
	
func change_scene(scene :String, use :bool = false, bg_idx :int = 0):
	if use:
		_texture_rect.texture = bgs[bg_idx]
		_animation_player.play("show")
		
		yield(_animation_player,"animation_finished")
		_has_session = true
		
	use_progress(false)
	get_tree().change_scene(scene)
	
func hide_transition():
	use_progress(false)
	
	if _has_session:
		_animation_player.play_backwards("show")
		_has_session = false
