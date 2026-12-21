extends MarginContainer
class_name Scoreboard

signal close

const scoreboard_item_scene = preload("res://assets/user_interface/scoreboard/item/scoreboard_item.tscn")

class ScoreData:
	var squad_id:int
	var squad_potrait_idx :int
	var squad_name :String
	var is_dead :bool
	
	var kill :int
	var dead :int
	var friendly_fire :int
	var total :int
	
	var kill_value :int
	var dead_value :int
	var friendly_fire_value :int
	var total_value :int
	
	func get_total() -> int:
		return kill - dead - friendly_fire
		
	func get_total_value() -> int:
		return kill_value - dead_value - friendly_fire_value
		
class ScoreboardData:
	var player_data :PlayerData
	var score_data :ScoreData = ScoreData.new()
	var squads :Dictionary = {} # [Any:ScoreData]
	
	func update_score(by_value :bool = false):
		score_data.kill = 0
		score_data.dead = 0
		score_data.friendly_fire = 0
		score_data.total = 0
		
		for s in squads.keys():
			score_data.kill += squads[s].kill_value if by_value else squads[s].kill
			score_data.dead += squads[s].dead_value if by_value else squads[s].dead
			score_data.friendly_fire += squads[s].friendly_fire_value if by_value else squads[s].friendly_fire
			score_data.total += squads[s].get_total_value() if by_value else squads[s].get_total()
		
	func get_total_score() -> int:
		return score_data.total
	
export var show_battle_time :bool
	
onready var list_score_holder = $Control/Control/VBoxContainer/SafeArea/MarginContainer/VBoxContainer/ScrollContainer/list_score_holder
onready var scores :Dictionary = Global.scores # {PlayerData:ScoreboardData}
onready var battle_time = $Control/Control/VBoxContainer/MarginContainer/HBoxContainer/battle_time
onready var by_count = $Control/Control/VBoxContainer/MarginContainer/HBoxContainer/HBoxContainer/by_count
onready var by_value = $Control/Control/VBoxContainer/MarginContainer/HBoxContainer/HBoxContainer/by_value
onready var snack_bar = $Control/snack_bar

var _pending_score_update :Array = []

func _ready():
	battle_time.visible = show_battle_time
	battle_time.text = Utils.format_time_full(Global.battle_time)
	
	if show_battle_time:
		Global.connect("on_global_tick", self ,"_on_global_tick")
		
	_on_by_count_pressed()
	
func _on_global_tick():
	battle_time.text = Utils.format_time_full(Global.battle_time)
	
func _process(delta):
	if not _pending_score_update.empty():
		_update_score(_pending_score_update.front())
		_pending_score_update.pop_front()

func init_scoreboard(players :Array):
	scores.clear()
	
	for p in players:
		scores[p] = ScoreboardData.new()
		scores[p].player_data = PlayerData.new()
		scores[p].player_data.from_dictionary(p.to_dictionary())
		
	ui_update()
	
func register_squad(p :PlayerData, s :SquadData):
	if not scores.has(p):
		return
		
	_register_squad(p,s)
	_pending_score_update.append(p)
	
func add_kill(p :PlayerData, s :SquadData, q :int, v:int):
	if not scores.has(p):
		return
		
	_register_squad(p,s)
	
	scores[p].squads[s.node_name].kill += q
	scores[p].squads[s.node_name].kill_value += v
	_pending_score_update.append(p)
	
func add_dead(p :PlayerData, s :SquadData, q :int, v:int):
	if not scores.has(p):
		return
		
	_register_squad(p,s)
	
	scores[p].squads[s.node_name].dead += q
	scores[p].squads[s.node_name].dead_value += v
	_pending_score_update.append(p)
	
func add_friendly_fire(p :PlayerData, s :SquadData, q :int, v:int):
	if not scores.has(p):
		return
		
	_register_squad(p,s)
	
	scores[p].squads[s.node_name].friendly_fire += q
	scores[p].squads[s.node_name].friendly_fire_value += v
	_pending_score_update.append(p)
	
func set_squad_dead(p :PlayerData, s :SquadData):
	if not scores.has(p):
		return
		
	if scores[p].squads.has(s.node_name):
		scores[p].squads[s.node_name].is_dead = true
		_pending_score_update.append(p)
	
func _register_squad(p,s):
	if not scores[p].squads.has(s.node_name):
		var d = ScoreData.new()
		d.squad_id = s.squad_id
		d.squad_potrait_idx = s.potrait_idx
		d.squad_name = s.squad_name
		d.is_dead = false
		
		scores[p].squads[s.node_name] = d
		
func _update_score(p):
	scores[p].update_score(by_value.disabled)
	ui_update(p.player_id)
	
func ui_update(player_id :String = "none"): # display score, just call this
	var prev_item = get_node_or_null(
		NodePath("%s/%s" % [list_score_holder.get_path(), player_id])
	)
	if prev_item != null:
		prev_item.update_ui(by_value.disabled) # by value if the button disable
		sort_score()
		return
	
	for i in list_score_holder.get_children():
		list_score_holder.remove_child(i)
		i.queue_free()
		
	for p in scores.keys():
		scores[p].update_score(by_value.disabled) # rebuild update
		var item = scoreboard_item_scene.instance()
		item.name = p.player_id
		item.data = scores[p]
		list_score_holder.add_child(item)
		item.update_ui(by_value.disabled)
		
	sort_score()
	
func sort_score():
	var children = list_score_holder.get_children()
	children.sort_custom(self, "_compare_by_total")
	for i in range(children.size()):
		list_score_holder.move_child(children[i], i)
		
func get_top() -> String:
	return list_score_holder.get_children().front().name
	
func _compare_by_total(a, b) -> bool:
	return a.data.get_total_score() > b.data.get_total_score()

func _on_by_count_pressed():
	by_count.disabled = true
	by_value.disabled = false
	ui_update()
	
	snack_bar.text = "By Count"
	snack_bar.show()
	
func _on_by_value_pressed():
	by_count.disabled = false
	by_value.disabled = true
	ui_update()
	
	snack_bar.text = "By Value"
	snack_bar.show()
	
func _on_back_pressed():
	emit_signal("close")


