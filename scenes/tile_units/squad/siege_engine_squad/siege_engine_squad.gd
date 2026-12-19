extends InfantrySquad
class_name SiegeEngineSquad

const push_siege_engines = [
	preload("res://assets/sounds/walks/engine_walk_1.wav"),
	preload("res://assets/sounds/walks/engine_walk_2.wav"),
	preload("res://assets/sounds/walks/engine_walk_3.wav"),
	preload("res://assets/sounds/walks/engine_walk_4.wav"),
	preload("res://assets/sounds/walks/engine_walk_5.wav")
]

const siege_breaks = [
	preload("res://assets/sounds/sfx/siege_break_1.wav"),
	preload("res://assets/sounds/sfx/siege_break_2.wav"),
	preload("res://assets/sounds/sfx/siege_break_3.wav"),
	preload("res://assets/sounds/sfx/siege_break_4.wav"),
	preload("res://assets/sounds/sfx/siege_break_5.wav")
]

export var siege_engine_scene :PackedScene
export var minimum_range :int = 2
export var siege_engine_ability_idx :int

var _minimum_range_tiles :Array = []
var _siege_engine :SiegeEngine
var _siege_engine_audio :AudioStreamPlayer3D

var _wood_particle :CPUParticles

var _use_special_ability :bool

func _ready():
	_siege_engine_audio = AudioStreamPlayer3D.new()
	_siege_engine_audio.bus = Global.bus_sfx
	_siege_engine_audio.unit_db = 5
	add_child(_siege_engine_audio)
	
	_wood_particle = preload("res://assets/wood_particle/wood_particle.tscn").instance()
	_wood_particle.set_as_toplevel(true)
	add_child(_wood_particle)
	
	squad_ability_idx = siege_engine_ability_idx
	
func _init_formations():
	#._init_formations()
	
	# Vector3.ZERO is reserve for siege engine
	_formation_offsets = [
		Vector3.ZERO + Vector3.LEFT,  Vector3.ZERO + Vector3.RIGHT
	]
	_formation_positions = _formation_offsets.duplicate()
	
func _spawn_members():
	_siege_engine = siege_engine_scene.instance()
	_siege_engine.connect("on_set_damage_to_tile", self, "_on_set_damage_to_tile")
	_siege_engine.squad = self
	add_child(_siege_engine)
	_siege_engine.set_as_toplevel(true)
	_siege_engine.translation = global_position
	
	._spawn_members()
	
func _on_set_damage_to_tile(_engine :SiegeEngine, center_tile_id :Vector2, attack_damage :int):
	if not _is_master:
		return
		
	# catapult deal AOE damage
	var tiles :Array = TileMapUtils.get_adjacent_tiles(
		TileMapUtils.get_directions(), center_tile_id, 1
	) + [center_tile_id]
	
	for tile_id in tiles:
		if not unit_position.has(tile_id):
			continue
			
		var unit_positions :Array = unit_position[tile_id]
		if unit_positions.empty():
			continue
			
		var dmg = attack_damage
		if tile_id != center_tile_id:
			dmg = attack_damage * 0.5 # half damage forsurounded
			
		_splash_damage(unit_positions, dmg)
	
func _splash_damage(unit_positions:Array, dmg :int):
	for enemy_squad in unit_positions:
		if not is_instance_valid(enemy_squad):
			continue
			
		var members :Array = enemy_squad.get_members()
		if members.empty():
			continue
			
		# set damage to random member
		var t = randi() % members.size()
		t = int(clamp(t, 1, members.size()))
		
		for _i in t:
			var idx :int = enemy_squad.get_member_index(members.pick_random())
			enemy_squad.take_damage(dmg, idx, get_path())
		
func _on_walking(delta :float):
	if _on_water:
		_row_on_water()
		
	else:
		_walking_on_land()
		
func _row_on_water():
	if not visible or not _is_moving or _has_enemy:
		return
		
	if not _walk_timer.is_stopped():
		return
		
	_walk_timer.wait_time = 3.0
	_walk_timer.start()
	
	_step_audio.stream = on_water
	_step_audio.play()
	
func _walking_on_land():
	if visible and _is_moving and _walk_timer.is_stopped():
		_walk_timer.wait_time = 0.5
		_walk_timer.start() 
		_step_audio.stream = push_siege_engines.pick_random()
		_step_audio.play()
			
func _ajust_formation(pos :Vector3, delta :float):
	#._ajust_formation(pos, delta)
	
	if is_dead or not _member_spawned:
		return
		
	var members = get_members()
	var basis :Basis = global_transform.basis
	var _formation_density = 0.25 if _on_water else formation_density
	
	for i in _formation_offsets.size():
		var offset :Vector3 = _formation_offsets[i] * _formation_density
		_formation_positions[i] = (pos + basis.xform(offset))
		
	for idx in members.size():
		var m = members[idx]
		if m.iddle or m.range_mode:
			if not visible or _on_water:
				m.translation = _formation_positions[idx]
				continue
				
			m.translation = m.translation.linear_interpolate(_formation_positions[idx], 5 * delta)
		
	if _siege_engine.iddle:
		_siege_engine.translation = pos
		
func _perform_range_attack():
	._perform_range_attack()
	
	var conditions = [is_dead, not _member_spawned, not can_attack, not _has_enemy]
	if  conditions.has(true):
		return
		
	if _range_attack_timer.is_stopped():
		_range_attack_timer.start()
		
		_range_engagement = true
		_melee_engagement = false
		
		_siege_engine.tile_target = enemy.current_tile
		_siege_engine.target_position = enemy.global_position
		_siege_engine.is_target_visible = enemy.visible
		_siege_engine.attack()
		
func set_on_water(v :bool):
	.set_on_water(v)
	
	_boat.show_boat_type(1)
	
func update_spotting():
	.update_spotting()
	
	_minimum_range_tiles = TileMapUtils.get_adjacent_tiles(
		TileMapUtils.ARROW_DIRECTIONS, current_tile, minimum_range
	)
	
	# too close
	# cant do shit
	# remove min ramge from ranges
	for id in _minimum_range_tiles:
		_attack_tile_ranges.erase(id)
		
func _is_still_in_ranges(target) -> bool:
	if _is_still_in_attack_range(target):
		return true
		
	return _is_still_in_melee_range(target)
	
func on_dead():
	yield(_on_siege_squad_destroyed(), "completed")
	.on_dead()
	
func _on_siege_squad_destroyed():
	yield(get_tree(),"idle_frame")
	
	floating_info.visible = false
	_siege_engine.visible = false
	
	if visible:
		_wood_particle.translation = global_position
		_wood_particle.translation.y += 0.15
		_wood_particle.emitting = true
		_siege_engine_audio.stream = siege_breaks.pick_random()
		_siege_engine_audio.play()
		
		yield(_siege_engine_audio,"finished")
		
	yield(get_tree().create_timer(1),"timeout")

func use_special_ability():
	rpc("_use_special_ability")

remotesync func _use_special_ability():
	_use_special_ability = true
	special_ability_activated()
	
func special_ability_activated():
	pass



















