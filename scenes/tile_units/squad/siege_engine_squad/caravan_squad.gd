extends SiegeEngineSquad

const horse_dead = [
	preload("res://assets/sounds/death/horse_dead_1.wav"),
	preload("res://assets/sounds/death/horse_dead_2.wav"),
	preload("res://assets/sounds/death/horse_dead_3.wav")
]

var _support_type :int
var _support_area :Array
var _halted_timer :Timer

func _ready():
	_halted_timer = Timer.new()
	_halted_timer.one_shot = true
	_halted_timer.wait_time = 25
	_halted_timer.connect("timeout", self, "_halted_timer_timeout")
	add_child(_halted_timer)
	
	minimum_range = 0
	_minimum_range_tiles = []
	
	_support_area = TileMapUtils.get_adjacent_tiles(
		TileMapUtils.ARROW_DIRECTIONS, current_tile, 2
	) + [current_tile]
	
	_set_variant()
	
func _init_formations():
	#._init_formations()
	
	# Vector3.ZERO is reserve for siege engine
	_formation_offsets = [
		Vector3.FORWARD + Vector3.LEFT, Vector3.FORWARD + Vector3.RIGHT,
		Vector3.BACK + Vector3.LEFT, Vector3.BACK + Vector3.RIGHT
	]
	_formation_positions = _formation_offsets.duplicate()
	
func _spawn_members():
	._spawn_members()
	
	_set_cargo()

func _set_variant():
	if member_melee_weapon_idx == 2:
		squad_ability_idx = 44
		_support_type = 0
	elif member_melee_weapon_idx == 12:
		squad_ability_idx = 45
		_support_type = 1
		
	if member_range_weapon_idx == 3:
		squad_ability_idx = 46
		_support_type = 2

func _set_cargo():
	if _support_type == 0:
		_siege_engine.set_display_cargo(0)
	elif _support_type == 1:
		_siege_engine.set_display_cargo(1)
		
	if _support_type == 2:
		_siege_engine.set_display_cargo(2)
		
func _halted_timer_timeout():
	_set_cargo()
	
func _on_current_tile_updated(from_id :Vector2, to_id :Vector2):
	._on_current_tile_updated(from_id, to_id)
	
	_support_area = TileMapUtils.get_adjacent_tiles(
		TileMapUtils.ARROW_DIRECTIONS, current_tile, 2
	) + [current_tile]
	
func _on_heal_timer():
	._on_heal_timer()
	
	if not _is_master or is_dead or not _halted_timer.is_stopped():
		return
		
	_heal_timer.wait_time = rand_range(4, 8)
	_heal_timer.start()
	
	var support_targets :Array
	var resurect_targets :Array
	
	for tile_id in _support_area:
		_get_squad_in_support_tile(tile_id, support_targets, resurect_targets)
		
	if _support_type == 0:
		_support_supply(support_targets, resurect_targets)
	elif _support_type == 1:
		_support_melee(support_targets)
	elif _support_type == 2:
		_support_range(support_targets)
		
func _support_supply(support_targets, resurect_targets):
	# because current root were actualy gameplay battle
	# just called existing function LOL
	if not Global.current_root:
		return
		
	for i in support_targets:
		var squad = get_node_or_null(i)
		if not is_instance_valid(squad):
			continue
			
		squad.set_modifiers([ [ modifier_heal, 0.1, 4, 0] ])
		
	Global.current_root.call_deferred("force_command", 4, support_targets)
	if not resurect_targets.empty():
		Global.current_root.call_deferred("force_command", 6, resurect_targets)
		
func _support_melee(support_targets):
	for i in support_targets:
		var squad = get_node_or_null(i)
		if not is_instance_valid(squad):
			continue
			
		squad.set_modifiers([
			[ modifier_melee_speed, 0.25, 4, 0], # melee attack speed
			[ modifier_damage_receive, -0.15, 4, 0], # damage receive
		])
	
func _support_range(support_targets):
	for i in support_targets:
		var squad = get_node_or_null(i)
		if not is_instance_valid(squad):
			continue
			
		if not squad.has_range_weapon():
			continue
			
		squad.set_modifiers([
			[ modifier_range_damage, 0.15, 4, 0], # range damage
			[ modifier_range_speed, 0.25, 4, 0], # range speed
		])
	
func _get_squad_in_support_tile(tile_id, support_targets, resurect_targets):
	if not unit_position.has(tile_id):
		return
		
	var unit_positions :Array = unit_position[tile_id]
	if unit_positions.empty():
		return
		
	for squad in unit_positions:
		if not is_instance_valid(squad):
			continue
			
		if squad.team != team or squad == self:
			continue
			
		support_targets.append(squad.get_path())
		
		var total_dead :int = squad.total_member - squad.member_alive
		if total_dead > 0:
			resurect_targets.append(squad.get_path())

func special_ability_activated():
	.special_ability_activated()
	
	_halted_timer.start()
	_siege_engine.set_display_cargo(-1)
	
	if not _is_master or is_dead:
		return
	
	var support_targets :Array
	var resurect_targets :Array
	
	for tile_id in _support_area:
		_get_squad_in_support_tile(tile_id, support_targets, resurect_targets)
		
	if squad_ability_idx == 44:
		_caravan_ability_supply(support_targets)
	elif squad_ability_idx == 45:
		_caravan_ability_melee()
	elif squad_ability_idx == 46:
		_caravan_ability_range(support_targets)
		
func _caravan_ability_supply(support_targets):
	
	# heal all to the full
	Global.current_root.call_deferred("force_command", 7, support_targets)
	
	# remove all modifier
	for i in support_targets:
		var squad = get_node_or_null(i)
		if not is_instance_valid(squad):
			continue
			
		var _mods = [
			squad.modifier_melee_speed,
			squad.modifier_range_speed,
			squad.modifier_move_speed,
			squad.modifier_damage_receive,
			squad.modifier_melee_damage,
			squad.modifier_range_damage,
		]
		squad.set_modifiers([], _mods)
		
func _caravan_ability_melee():
	if not Global.current_root:
		return
	
	Global.current_root.call_deferred("call_random_enlisted", self)
	
func _caravan_ability_range(support_targets):
	if not Global.current_root:
		return
		
	for i in support_targets:
		var squad = get_node_or_null(i)
		if not is_instance_valid(squad):
			continue
			
		if not squad.has_range_weapon():
			continue
			
		squad.set_modifiers([ [ modifier_range_damage, 0.25, 10, 12] ]) # range damage
		Global.current_root.call_deferred("add_modifier_overtime_bleed_damage", squad)
			
func _on_siege_squad_destroyed():
	#._on_siege_squad_destroyed()
	yield(get_tree(),"idle_frame")
	
	floating_info.visible = false
	#_siege_engine.visible = false
	
	_siege_engine.dead()
	
	if visible:
		_siege_engine_audio.stream = horse_dead.pick_random()
		_siege_engine_audio.play()
		
		yield(_siege_engine_audio,"finished")
		
	yield(get_tree().create_timer(1),"timeout")
