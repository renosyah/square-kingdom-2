extends SquadMember
class_name InfantryMember

onready var leg_animation_state = $leg_animation_tree.get("parameters/playback")
onready var body_animation_state = $body_animation_tree.get("parameters/playback")
onready var tween = $Tween

onready var pivot = $pivot
onready var headgear_holder = $pivot/body/head
onready var armor_holder = $pivot/body
onready var weapon_holder = $pivot/body/hand_r/weapon_holder
onready var shield_holder = $pivot/body/hand_l/shield_holder
onready var range_weapon_holder = $pivot/body/hand_r/range_weapon_holder

onready var range_storage_holder = $pivot/body/range_storage_holder
onready var melee_storage_holder = $pivot/body/melee_storage_holder
onready var shield_storage_holder = $pivot/body/shield_storage_holder

var _headgear :Headgear
var _armor :Equipment
var _shield :Equipment
var _melee_weapon :MeleeWeapon
var _range_weapon :RangeWeapon

onready var auto_iddle_timer = $auto_iddle_timer
onready var head = $pivot/body/head/head

onready var uniforms = [
	$pivot/body/body,
	$pivot/body/hand_r/hand_r,
	$pivot/body/hand_l/hand_l,
	$pivot/leg_r/leg_r,
	$pivot/leg_l/leg_l
]

var _last_pos :Vector3
var _current_anim_body :String
var _current_anim_walk :String
var _squad_current_tile :Vector2


func _ready():
	apply_equipment()
	_current_anim_walk = "on_sadle" if on_horse else "iddle"
	leg_animation_state.travel(_current_anim_walk)
	
func resurect():
	.resurect()
	
	visible = true
	
	if _headgear:
		_headgear.visible = true
		head.visible = _headgear.show_head
		
	if _armor:
		_armor.visible = true
		
	_current_anim_body = "iddle"
	_current_anim_walk = "on_sadle" if on_horse else "iddle"
	
	body_animation_state.start(_current_anim_body)
	leg_animation_state.start(_current_anim_walk)
	
	
func apply_equipment():
	head.visible = true
	
	# remove currently equiped
	var current = [_headgear, _melee_weapon, _shield, _armor, _range_weapon]
	for i in current:
		if is_instance_valid(i):
			i.queue_free()
			
	# remove currently stored
	var current_storeds = [melee_storage_holder, shield_storage_holder, range_storage_holder]
	for current_stored in current_storeds:
		for i in current_stored.get_children():
			current_stored.remove_child(i)
			i.queue_free()
			
	if headgear:
		var w = headgear.instance()
		headgear_holder.add_child(w)
		_headgear = w
		head.visible = _headgear.show_head
		
	if armor:
		var w = armor.instance()
		armor_holder.add_child(w)
		_armor = w
		
	if melee_weapon:
		if is_bannerman:
			var w = preload("res://scenes/equipment/banner/banner.tscn").instance()
			w.banner_icon = banner_icon
			w.material = material
			weapon_holder.add_child(w)
			_melee_weapon = w
			
		else:
			var w = melee_weapon.instance()
			weapon_holder.add_child(w)
			
			if w.show_on_stored:
				melee_storage_holder.add_child(w.duplicate())
				
			_melee_weapon = w
		
	if shield:
		var w = shield.instance()
		shield_holder.add_child(w)
		shield_storage_holder.add_child(w.duplicate())
		_shield = w
	
	if range_weapon:
		var w = range_weapon.instance()
		range_weapon_holder.add_child(w)
		
		if w.show_on_stored:
			range_storage_holder.add_child(w.duplicate())
			
		_range_weapon = w
		
		if squad:
			_range_weapon.is_master = squad.is_master
			_range_weapon.connect("on_hit", self, "_on_projectile_on_hit")
		
	for i in uniforms:
		var m :MeshInstance = i
		m.set_surface_material(0, material)
	
	if range_weapon:
		prepare_range_weapon()
		_current_anim_body = _range_weapon.ready_animation
		body_animation_state.travel(_current_anim_body)
		return
		
	if melee_weapon:
		prepare_melee_weapon()
		_current_anim_body = _melee_weapon.ready_animation
		body_animation_state.travel(_current_anim_body)
		
func prepare_melee_weapon():
	.prepare_melee_weapon()

	melee_mode = true
	range_mode = false
	
	weapon_holder.visible = true
	shield_holder.visible = true
	range_weapon_holder.visible = false
	
	range_storage_holder.visible = true
	melee_storage_holder.visible = false
	shield_storage_holder.visible = false

func prepare_range_weapon():
	.prepare_range_weapon()
	
	melee_mode = false
	range_mode = true
	
	weapon_holder.visible = false
	shield_holder.visible = false
	range_weapon_holder.visible = true
	
	range_storage_holder.visible = false
	melee_storage_holder.visible = true
	shield_storage_holder.visible = true
	
func melee_attack():
	#.melee_attack()
	
	if is_dead or not iddle:
		return
		
	enemy_assign = true
	iddle = false
	
	_last_pos = global_position
	
	prepare_melee_weapon()
	_look_at(enemy.global_position)
	
	if not on_horse:
		var pos = enemy.global_position
		var y_pos = pos.y
		pos.y = global_position.y
		
		var offset = pos.direction_to(global_position) * 0.35
		tween.interpolate_property(self, "translation", global_position, pos + offset, 0.8)
		tween.start()
		yield(tween,"tween_completed")
		global_position.y = y_pos
		
	_current_anim_body = _melee_weapon.attack_animations.pick_random()
	body_animation_state.travel(_current_anim_body)
	auto_iddle_timer.start()
	
func attack_has_splash() -> bool:
	if range_mode and _range_weapon:
		return _range_weapon.has_splash_damage
	elif melee_mode and _melee_weapon:
		return _melee_weapon.has_splash_damage
	return false
	
func has_hit_chance() -> bool:
	var r = randf()
	if range_mode and _range_weapon:
		return r < _range_weapon.accuration
	elif melee_mode and _melee_weapon:
		return r < _melee_weapon.hit_chance
	return r < 0.5
	
func _on_melee_attack_performed():
	if not squad:
		return
		
	if squad.visible:
		_combat_sound.stream = _melee_weapon.get_sound()
		_combat_sound.play()
	
	if not on_horse:
		global_position.y = _last_pos.y
		tween.interpolate_property(self, "translation", global_position, _last_pos, 1.2)
		tween.start()
		yield(tween,"tween_completed")
		
	if is_instance_valid(enemy):
		var melee_dmg = _melee_weapon.get_attack_damage(enemy, enemy.squad.squad_attribute)
		emit_signal("on_set_damage_to_target", self, enemy, target_idx, melee_dmg)
	
	iddle = true
	enemy = null
	enemy_assign = false
	auto_iddle_timer.stop()
	
func range_attack():
	#.range_attack()
	
	if is_dead or not iddle:
		return
		
	enemy_assign = true
	iddle = false
	
	prepare_range_weapon()
	_look_at(enemy.global_position)
	
	_current_anim_body = _range_weapon.attack_animation
	body_animation_state.travel(_current_anim_body)
	auto_iddle_timer.start()
	
func _on_pulling_bow():
	_range_weapon.pull()
	
func _on_release_bow():
	_range_weapon.release()
	
	if squad.visible:
		# because all member fire at same time
		# audio became louder
		if squad.rapid_fire_mode:
			_combat_sound.stream = _range_weapon.get_sound()
			_combat_sound.play()
			
		else:
			emit_signal("on_play_shot_audio", _range_weapon.get_sound())
		
	if not is_instance_valid(enemy):
		return
		
	var enemy_pos :Vector3 = enemy.global_position
	var enemy_squad = enemy.squad
	if not is_instance_valid(enemy_squad):
		return

	var target_tile :Vector2 = enemy_squad.current_tile
	var attack_damage = _range_weapon.get_projectile_damage(enemy, enemy_squad.squad_attribute)
	var visible_projectile :bool =  enemy_squad.visible or squad.visible
	
	_range_weapon.shot_projectile(target_tile, attack_damage, enemy_pos, visible_projectile)
	
func _on_projectile_on_hit(target_tile :Vector2, attack_damage :int):
	emit_signal("on_set_damage_to_tile", self, target_tile, attack_damage)
	
func _on_range_attack_performed():
	iddle = true
	enemy = null
	enemy_assign = false
	
	auto_iddle_timer.stop()
	
func take_damage(amount :int):
	.take_damage(amount)
	
	if is_dead:
		return
		
	# little bit mechanism of losing
	# gear on damages
	var ratio = float(hp) / float(max_hp)
	if ratio < 0.6 and _headgear:
		_headgear.visible = false
		head.visible = true
		return
		
	if ratio < 0.4 and _armor:
		_armor.visible = false
		
func moving(delta :float):
	.moving(delta)
	
	if is_dead or not squad.visible:
		return
		
	var _not_mounted = not on_horse
	var _on_water = squad.is_on_water()
	var _not_on_water = not _on_water
	var _in_engagement = squad.has_enemy()
	var _is_moving = squad.is_moving() and (not _in_engagement) and _not_mounted
	
	if iddle:
		if range_mode:
			var anim = _range_weapon.walk_animation if (_is_moving and _not_on_water) else _range_weapon.ready_animation
			if _current_anim_body != anim:
				_current_anim_body = anim
				body_animation_state.travel(_current_anim_body)
			
		if melee_mode:
			var attack_move = squad.attack_move
			var _moving_inland = (_is_moving and not attack_move)
			var anim = _melee_weapon.walk_animation if (_moving_inland and _not_on_water) else _melee_weapon.ready_animation
			if _current_anim_body != anim:
				_current_anim_body = anim
				body_animation_state.travel(_current_anim_body)
		
	if _not_mounted:
		var anim = "iddle"
		var _on_melee_combat = enemy_assign and melee_mode
		var _on_range_combat = enemy_assign and range_mode
		
		if _is_moving and _on_water:
			anim = "iddle"
		elif _is_moving or _on_melee_combat:
			anim = "walk"
		elif _on_range_combat:
			anim = "iddle"
			
		if _current_anim_walk != anim:
			_current_anim_walk = anim
			leg_animation_state.travel(_current_anim_walk)
			
	
func set_dead():
	.set_dead()
	
	_current_anim_body = "die"
	_current_anim_walk = "die"
	
	body_animation_state.start(_current_anim_body)
	leg_animation_state.start(_current_anim_walk)
	
	_squad_current_tile = squad.current_tile
	
	if is_bannerman and Global.current_root:
		Global.current_root.stash_corpses(_melee_weapon, _squad_current_tile)
		
func _on_died_anim():
	if not Global.current_root:
		return
		
	if Global.current_root.has_method("stash_corpses"):
		Global.current_root.stash_corpses(pivot, _squad_current_tile)
		
	visible = false
	

func _on_auto_iddle_timer_timeout():
	iddle = true
	enemy = null
	enemy_assign = false
