extends Node

const dekstops =  ["Server", "Windows", "WinRT", "X11"]

func _ready():
	randomize()
	
	SaveLoad.ensure_dir("user://%s/" % map_dir)
	
	init_save_load_map()
	setup_transition()
	load_player_data()
	setup_tick()
	load_squads()
	load_army()
	set_default_squad_army()
	setup_music()
	setup_audio_pools()
	load_Setting()
	
##########################################  tick  ############################################

signal on_global_tick

var _tick :Timer

func setup_tick():
	_tick = Timer.new()
	_tick.wait_time = 1
	_tick.one_shot = true
	_tick.connect("timeout", self, "_on_tick")
	add_child(_tick)
	_tick.start()
	
func _on_tick():
	emit_signal("on_global_tick")
	_tick.start()
	
##########################################  player data  ############################################

var player_materials = [] # SpatialMaterial

const player_data_filepath :String = "player_data.dat"
var player_data :PlayerData

func monitor_network():
	Network.connect("server_player_connected", self, "_on_player_connected")
	Network.connect("client_player_connected", self, "_on_player_connected")
	
func _on_player_connected(player_network_unique_id :int):
	player_data.player_network_id = player_network_unique_id

func load_player_data():
	player_data = PlayerData.new()
	var data = SaveLoad.load_save(player_data_filepath, true)
	if data == null:
		player_data.player_id = Utils.create_unique_id()
		player_data.player_name = OS.get_name()
		player_data.team = 1
		player_data.color_idx = randi() % EntityIndex.player_colors.size()  # exlude last
		player_data.potrait_idx = randi() % EntityIndex.squad_potraits.size()
		save_player_data()
		
	else:
		player_data.from_dictionary(data)
		
	
	for i in EntityIndex.player_colors:
		var material = SpatialMaterial.new()
		material.flags_vertex_lighting = true
		material.vertex_color_use_as_albedo = true
		material.albedo_color = i
		material.flags_do_not_receive_shadows = true
		player_materials.append(material)
		
func save_player_data():
	SaveLoad.save(player_data_filepath, player_data.to_dictionary(), true)
	
##########################################  maps  ############################################
# for load and save maps
const map_dir = "map"
var save_load_map :SaveLoadImproved

onready var current_tile_map_manifest_datas :Array = [] # [ TileMapFileManifest ]

func init_save_load_map():
	save_load_map = preload("res://addons/save_load/save_load_improve.tscn").instance()
	add_child(save_load_map)
	
func load_maps() :
	current_tile_map_manifest_datas.clear()
	var list :PoolStringArray = Utils.get_all_resources("user://%s/" % map_dir, ["manifest"])
	for i in list:
		var m :TileMapFileManifest = TileMapFileManifest.new()
		var data = SaveLoad.load_save(i,false)
		m.from_dictionary(data)
		current_tile_map_manifest_datas.append(m)
		
func save_map(filename :String, data, use_prefix = true):
	var path = "%s/%s" %[map_dir, filename] if use_prefix else filename
	save_load_map.save_data_async(path, data, use_prefix)
	
##########################################  selected map  ############################################

var current_tile_map_manifest_data :TileMapFileManifest
var current_tile_map_file_data :TileMapFileData

func empty_map_data(map_name :String, map_size :int):
	current_tile_map_manifest_data = TileMapFileManifest.new()
	current_tile_map_manifest_data.map_name = map_name
	current_tile_map_manifest_data.map_size = map_size
	current_tile_map_manifest_data.map_file_path = "user://%s/%s.map" % [map_dir, map_name.hash()]
	current_tile_map_manifest_data.map_image_file_path = "user://%s/%s.png" % [map_dir, map_name.hash()]
	
	current_tile_map_file_data = TileMapUtils.generate_empty_tile_map(
		current_tile_map_manifest_data.map_size, 1
	)
	
func null_map_data():
	current_tile_map_manifest_data = null
	current_tile_map_file_data = null
	
func set_active_map(manif :TileMapFileManifest):
	current_tile_map_manifest_data = manif
	
	save_load_map.load_data_async(manif.map_file_path,false)
	var results = yield(save_load_map,"load_done")
	current_tile_map_file_data = TileMapFileData.new()
	current_tile_map_file_data.from_dictionary(results[1])
	
func save_edited_map(vp :Viewport):
	yield(_save_map(),"completed")
	yield(_save_manifest(vp),"completed")
	
func _save_map():
	var map_file_path = current_tile_map_manifest_data.map_file_path
	save_map(map_file_path, current_tile_map_file_data.to_dictionary(), false)
	yield(save_load_map,"save_done")
	
func _save_manifest(vp :Viewport):
	var map_name = current_tile_map_manifest_data.map_name
	var file_path = "user://%s/%s.manifest" % [map_dir, map_name.hash()]
	yield(save_ss(current_tile_map_manifest_data.map_image_file_path, vp), "completed")
	
	# uses save load, cause data not that many LOL
	SaveLoad.save(file_path, current_tile_map_manifest_data.to_dictionary(), false)
	
func delete_map():
	var map_name = current_tile_map_manifest_data.map_name
	SaveLoad.delete_save("user://%s/%s.manifest" % [map_dir, map_name.hash()], false)
	
	var map_file_path = current_tile_map_manifest_data.map_file_path
	SaveLoad.delete_save(map_file_path, false)
	
	var map_image_file_path = current_tile_map_manifest_data.map_image_file_path
	SaveLoad.delete_save(map_image_file_path, false)
	
func save_ss(img_path:String, vp :Viewport):
	var img: Image = vp.get_texture().get_data()
	img.flip_y()
	
	var w = img.get_width()
	var h = img.get_height()
	var crop_rect = Rect2((w - 512)/2, (h - 512)/2, 512, 512)
	var cropped_img = Image.new()
	cropped_img.create(512, 512, false, img.get_format())
	cropped_img.blit_rect(img, crop_rect, Vector2(0,0))
	cropped_img.save_png(img_path)
	yield(get_tree(),"idle_frame")
	
##########################################  music  ############################################
const main_music = "res://music/medieval_theme.ogg"
const victory_music = "res://music/victory.ogg"
const defeated_music = "res://music/defeated.ogg"

var music :AudioStreamPlayer
const bus_music = "music"
const bus_sfx = "sfx"
const bus_voice = "voice"

var audio_pools :Array = []

func setup_music():
	music = AudioStreamPlayer.new()
	music.bus = bus_music
	music.volume_db = -8.0
	add_child(music)
	
	play_main_music()
	
func play_main_music():
	if ResourceLoader.exists(main_music):
		music.stream = preload(main_music)
		music.play()
		
func play_end_game_music():
	if is_win:
		if ResourceLoader.exists(victory_music):
			music.stream = preload(victory_music)
			music.play()
		
	else:
		if ResourceLoader.exists(defeated_music):
			music.stream = preload(defeated_music)
			music.play()

func set_bus_volume(bus_name :String, volume :float, mute :bool = false):
	var bus_index = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus_index, linear2db(volume)) 
	
func set_bus_mute(bus_name :String, v :bool):
	var bus_index = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_mute(bus_index, v)
	
func setup_audio_pools():
	for i in 4:
		var a = AudioStreamPlayer3D.new()
		a.bus = bus_sfx
		add_child(a)
		audio_pools.append(a)
	
func get_audio_player() -> AudioStreamPlayer3D:
	for p in audio_pools:
		if not p.playing:
			return p
			
	return null
	
##########################################  setting  ############################################
signal on_setting_updated(data)

const setting_filepath :String = "setting.dat"
var setting_data :SettingData

func load_Setting():
	setting_data = SettingData.new()
	var data = SaveLoad.load_save(setting_filepath, true)
	if data == null:
		setting_data = SettingData.new()
		save_setting()
		
	else:
		setting_data.from_dictionary(data)
		
	# apply audio setting
	var audios = {
		bus_music:setting_data.music,
		bus_sfx:setting_data.sfx,
		bus_voice:setting_data.voice
	}
	for key in audios.keys():
		set_bus_volume(key, audios[key])
		set_bus_mute(key, setting_data.mute)
		
func setting_updated():
	emit_signal("on_setting_updated", setting_data)

func save_setting():
	SaveLoad.save(setting_filepath, setting_data.to_dictionary(), true)

##########################################  transisiion  ############################################
var transition :CanvasLayer

func setup_transition():
	transition = preload("res://assets/user_interface/transision_screen/transision_screen.tscn").instance()
	add_child(transition)
	
func change_scene(scene :String, use :bool = false, bg_idx :int = 0):
	transition.change_scene(scene, use, bg_idx)
	
func use_progress(v):
	transition.update_progress(0,1)
	transition.use_progress(v)
	
func update_progress(v,t):
	transition.update_progress(v,t)
	
func hide_transition():
	transition.hide_transition()
	
##########################################  army editor  ############################################
const default_squads_filepath :String = "custom_squads.dat"
const default_army_filepath :String = "custom_army.dat"

const template_squads = [
	preload("res://data/squad_data/peasant.tres"),#0
	preload("res://data/squad_data/axeman.tres"),
	preload("res://data/squad_data/javeliner.tres"),
	preload("res://data/squad_data/spearman.tres"),
	preload("res://data/squad_data/swordman.tres"),
	preload("res://data/squad_data/archer.tres"),#5
	preload("res://data/squad_data/arabian_spearman.tres"),
	preload("res://data/squad_data/arabian_swordman.tres"),
	preload("res://data/squad_data/arabian_archer.tres"),
	preload("res://data/squad_data/pikeman.tres"),
	preload("res://data/squad_data/knight.tres"), # 10
	preload("res://data/squad_data/crossbowman.tres"),
	preload("res://data/squad_data/elite_guard.tres"),
	preload("res://data/squad_data/huscarls.tres"),
	preload("res://data/squad_data/longbowman.tres"),
	preload("res://data/squad_data/cavalry_spear.tres"), #15
	preload("res://data/squad_data/cavalry_sword.tres"),
	preload("res://data/squad_data/cavalry_archer.tres"),
	preload("res://data/squad_data/cavalry_lancer.tres"),
	preload("res://data/squad_data/cavalry_paladin.tres"),
	preload("res://data/squad_data/cavalry_household.tres"), # 20
	preload("res://data/squad_data/engine_catapult.tres"),
	preload("res://data/squad_data/engine_balista.tres"),
	preload("res://data/squad_data/engine_trebuchet.tres"),
	preload("res://data/squad_data/engine_caravan_1.tres"),
	preload("res://data/squad_data/engine_caravan_2.tres"),
	preload("res://data/squad_data/engine_caravan_3.tres")
]

const default_veterancies = [0,0,0,0,0,0,0,0,0]

# why current_army is array of int
# its a value of index of custom_squads
# so if anything in custom_squads update
# current_army will also updated too
var current_player :PlayerData # specific for game session
var current_squads :Array = [] # [SquadData] copied
var current_army :Array = [] # [int]
var current_army_cards :Array = [] #[ArmyCardData]
var current_army_veterancies :Array = [0,0,0,0,0,0,0,0,0] # index corespond to current_army, must always set

# run once
func set_default_squad_army():
	for i in 4:
		var c = ArmyCardData.new()
		c.generate_card([], randf() < 0.5)
		current_army_cards.append(c)
	
	if not current_squads.empty(): # chech
		return
		
	for i in template_squads:
		current_squads.append(i.duplicate())
		
	current_army = [3,3,4,4,5,5,11,15]
	sort_army(current_army)
	
	save_squads()
	save_army()
	
func load_squads(filepath :String = default_squads_filepath):
	current_squads = []
	var data = SaveLoad.load_save(filepath, true)
	if data != null:
		var _loaded_squads = []
		for i in data["s"]:
			var s :SquadData = SquadData.new()
			s.from_dictionary(i)
			_loaded_squads.append(s)
			
		# set current by : templater + loaded
		var _squads = template_squads + _loaded_squads
		for sq in _squads:
			current_squads.append(sq.duplicate())
			
func save_squads(filepath :String = default_squads_filepath):
	var datas = []
	for i in current_squads:
		var s :SquadData = i
		datas.append(s.to_dictionary())
		
	# remove template squad
	for _i in template_squads.size():
		datas.pop_front()
		
	var data :Dictionary = {"s":datas}
	SaveLoad.save(filepath, data, true)
	
func load_army(filepath :String = default_army_filepath):
	current_army = []
	var data = SaveLoad.load_save(filepath, true)
	if data != null:
		current_army = data.get("a", current_army)
		current_army_veterancies = data.get("b", current_army_veterancies)
		
func save_army(filepath :String = default_army_filepath):
	var data :Dictionary = {"a":current_army,"b":current_army_veterancies}
	SaveLoad.save(filepath, data, true)
	
##########################################  lobby & gameplay  ############################################
const max_army_size :int = 9

# players
var players :Array = [] # list of players in MP
var bot_players :Array = [] # list of bot players in MP
var bot_player_armies :Dictionary = {} # {bot_player_id:[int]}

# battle setting
var current_root :Node
var battle_time :int
var scores :Dictionary = {}
var is_win :bool
var player_map_data_received :Array = []

var enable_fort :bool = true # just for MP BATTLE
var enable_bandit :bool = true
var biom :int

# position:[
#	enable fort, 
#	fort size: 2 & 3, 
#	type: 0=palisade,1=fort,2=stone,
#	gate_stat: 0=none,1:closed,2:open,3:destroyed
#	building type: 0=camps,1=village,2=house
#]
var spawn_point_forts :Dictionary = {
	0:[true, 2, 0, 1, 0], # TOP
	1:[true, 2, 0, 1, 0], # DOWN
	2:[true, 2, 0, 1, 0], # LEFT
	3:[true, 2, 0, 1, 0], # RIGHT
	4:[true, 2, 0, 0, 0], # center of map
}

# battle objective for each player
# inflict as much loses to anemy
# accumulate point of enemy unit value
# player_id : [progress, total]
var objectives :Dictionary = {} # all side, but only server can evaluate
var value_target_mult :float = 3.5 # 250% more to be needed

# for local
func objective_get_total(armies :Array, veterancies :Array) -> int:
	return int(get_army_value(armies, veterancies) * 1.5)
	
func submit_total():
	if not NetworkLobbyManager.is_server():
		rpc("_submit_total", [current_player.player_id, objective_get_total(current_army, current_army_veterancies)])
		return
		
	# for server and his bots
	var datas :Array = [
		[current_player.player_id, objective_get_total(current_army, current_army_veterancies)]
	]
	for id in bot_player_armies.keys():
		datas.append([id, objective_get_total(bot_player_armies[id], default_veterancies)])
	
	
	rpc("_submit_total", datas)
	
remotesync func _submit_total(datas :Array):
	for i in datas:
		var player_id:String = i[0]
		var total :int = i[1]
		objectives[player_id] = [0, total]

func get_total_cards_extra_bonuses(cards :Array) -> ArmyCardData:
	var c = ArmyCardData.new()
	for i in cards:
		var _c :ArmyCardData = i
		c.sum(_c.get_extra())
		
	return c

func prepare_army(army :Array, spawn_pos :Vector2, player :PlayerData, sum_card :ArmyCardData = null, vets :Array = []) -> Array:
	var datas = []
	
	var extra = {}
	if sum_card != null:
		extra = sum_card.get_extra()
		
	var tiles = [spawn_pos] + TileMapUtils.get_adjacent_tiles(
		TileMapUtils.ARROW_DIRECTIONS, spawn_pos, 1
	)
	var tile_idx = 0
	for idx in army.size():
		if tile_idx > tiles.size() - 1:
			tile_idx = 0
		
		var tile_id = tiles[tile_idx]
		var squad :SquadData = prepare_squad(idx, army[idx], player, tile_id, extra, vets[idx])
		datas.append(squad)
		
		tile_idx += 1
		
	return datas
	
func get_army_value(armies :Array, veterancies :Array) -> int:
	var v = 0
	var idx = 0
	
	for i in armies:
		var s :SquadData = current_squads[i]
		v += s.get_value() * s.total_member
		v += (15 * veterancies[idx])
		idx += 1
		
	return v
	
func sort_army(datas :Array):
	datas.sort_custom(self, "_sort_by_order")
	
func _sort_by_order(a, b):
	return current_squads[a].sort_order < current_squads[b].sort_order

# idx is from current_army
func prepare_squad(i :int, squad_idx :int, player :PlayerData, tile_id :Vector2, extra :Dictionary, vet_level :int) -> SquadData:
	var data :SquadData = current_squads[squad_idx].duplicate()
	
	data.extra = {}
	data.append_extra(extra)
	data.append_extra(EntityIndex.personal_equipments[data.personal_equipment_idx][3])
	data.append_extra(EntityIndex.perks[data.perk_idx][3])
	data.append_extra(EntityIndex.banner_bonus[data.banner_icon_idx])
	
	data.squad_id = i
	data.sort_order = i
	data.network_id = player.player_network_id
	data.player_id = player.player_id
	data.node_name = "squad_%s_%s" % [player.player_id, Utils.create_unique_id()]
	data.current_tile = tile_id
	data.move_tile = tile_id
	data.color_idx = player.color_idx
	data.team = player.team
	data.veterancy_level = vet_level
	
	# 1st position is commander
	if i == 0:
		data.icon_idx = 6
		data.is_commander = true
		
		# if no ability set
		# the special for commander will be set instead
		if data.squad_ability_idx == 0:
			data.squad_ability_idx = 18
		
	return data
	
const bot_titles = {
#	2: "Knight",
#	3: "Lord",
	4: "Baron",
	5: "Count",
	6: "Marquess",
	7: "Duke",
	8: "Prince",
	9: "King"
}
	
func create_bot_player(title :int) -> Array:
	var p = PlayerData.new()
	p.player_network_id = 1
	p.player_id = "bot_%s" % Utils.create_unique_id()
	p.player_name = "%s %s" % [bot_titles[title], RandomNameGenerator.generate_name()]
	p.team = bot_players.size() + players.size() + 1
	p.color_idx = randi() % (EntityIndex.player_colors.size() - 1) # exlude last
	p.potrait_idx = randi() % EntityIndex.squad_potraits.size()
	p.spawn_position = bot_players.size() + players.size()
	
	var _bot_player_armies = []
	var i = 0
	
	var types = ['mix', 'inf']
	var type = types.pick_random()
	
	while i < title:
		var idx = randi() % current_squads.size()
		var s :SquadData = current_squads[idx]
		
		if type == 'inf' and s.is_mounted:
			continue
			
		# prevent use of forbiden arsenal
		var m = s.member_melee_weapon_idx
		var r = s.member_range_weapon_idx
		if m == 17 or r  == 9:
			continue
			
		_bot_player_armies.append(idx)
		i += 1
	
	sort_army(_bot_player_armies)
	return [p, _bot_player_armies]

##########################################  lobby & gameplay client  ############################################
# client could be anywhere eiter in lobby or still look at last match score
# put the code here so he can always join next battle

func connect_signals_lobby() -> void:
	_connect_signal("on_host_ready", "_on_host_ready")
	_connect_signal("on_host_disconnected", "_on_leave")
	_connect_signal("on_leave", "_on_leave")
	_connect_signal("on_kicked_by_host", "_on_leave")

func disconnect_signals_lobby() -> void:
	_disconnect_signal("on_host_ready", "_on_host_ready")
	_disconnect_signal("on_host_disconnected", "_on_leave")
	_disconnect_signal("on_leave", "_on_leave")
	_disconnect_signal("on_kicked_by_host", "_on_leave")

func _connect_signal(sig, _sig):
	if not NetworkLobbyManager.is_connected(sig, self, _sig):
		NetworkLobbyManager.connect(sig, self, _sig)
		
func _disconnect_signal(sig, _sig):
	if NetworkLobbyManager.is_connected(sig, self, _sig):
		NetworkLobbyManager.disconnect(sig, self, _sig)
		
func _on_host_ready():
	var idx_bg = [1, 2, 3, 4]
	var idx_bg_desert = [5, 6]
	var idx = idx_bg_desert.pick_random() if biom == 1 else idx_bg.pick_random()
	
	# all peers submit their own army value total
	submit_total()
	change_scene("res://menus/gameplay/client/client.tscn", true, idx)
	
func _on_leave():
	disconnect_signals_lobby()
	change_scene("res://menus/main_menu/main_menu.tscn", true)














