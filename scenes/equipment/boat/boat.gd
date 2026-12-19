extends Spatial

const siege_breaks = [
	preload("res://assets/sounds/sfx/siege_break_1.wav"),
	preload("res://assets/sounds/sfx/siege_break_2.wav"),
	preload("res://assets/sounds/sfx/siege_break_3.wav"),
	preload("res://assets/sounds/sfx/siege_break_4.wav"),
	preload("res://assets/sounds/sfx/siege_break_5.wav")
]

var _siege_engine_audio :AudioStreamPlayer3D
var _wood_particle :CPUParticles

onready var boat = $Spatial/boat
onready var raft =  $Spatial/raft
onready var sields = $Spatial/boat/Spatial3

onready var animation_player = $AnimationPlayer

func _ready():
	_siege_engine_audio = AudioStreamPlayer3D.new()
	_siege_engine_audio.bus = Global.bus_sfx
	_siege_engine_audio.unit_db = 5
	add_child(_siege_engine_audio)
	
	_wood_particle = preload("res://assets/wood_particle/wood_particle.tscn").instance()
	_wood_particle.set_as_toplevel(true)
	add_child(_wood_particle)
	
func pop_boat(v :bool):
	if v:
		visible = v
		animation_player.play("boat_pop")
		
	else:
		animation_player.play_backwards("boat_pop")
		yield(animation_player, "animation_finished")
		visible = v
	
func show_boat_type(type :int):
	boat.visible = false
	raft.visible = false
	sields.visible = false
	
	match type:
		0:
			boat.visible = true
		1:
			raft.visible = true
		2:
			boat.visible = true
			sields.visible = true
	
func dead():
	show_boat_type(-1)
	
	_wood_particle.translation = global_position
	_wood_particle.translation.y += 0.15
	_wood_particle.emitting = true
	
	_siege_engine_audio.stream = siege_breaks.pick_random()
	_siege_engine_audio.play()
