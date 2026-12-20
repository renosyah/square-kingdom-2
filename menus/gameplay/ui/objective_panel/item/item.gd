extends HBoxContainer

var player :PlayerData

onready var bg = $team/bg
onready var team = $team/team
onready var potrait = $ColorRect/potrait
onready var player_name = $player_name
onready var progress_bar = $MarginContainer/MarginContainer/ProgressBar
onready var text_progress = $text_progress

func _ready():
	team.text = "%s" % player.team
	player_name.text = "%s" % player.player_name
	bg.self_modulate = EntityIndex.player_colors[player.color_idx]
	potrait.texture = EntityIndex.squad_potraits[player.potrait_idx]
	
func update_progress(v:int, t:int):
	progress_bar.value = float(v)
	progress_bar.max_value = float(t)
	text_progress.text = "%s/%s" % [v, t]
