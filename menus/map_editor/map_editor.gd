extends Node

const navigable_tiles = [0,1,2,3,4]

onready var ui = $ui
onready var movable_camera = $movable_camera
onready var editable_tile_map = $editable_tile_map
onready var clickable_floor = $clickable_floor
onready var highlights = $highlights
onready var spawn_tiles = $spawn_tiles
onready var batch_spawner = $batch_spawner
onready var batch_despawner = $batch_despawner
onready var untouch_tiles = TileIndex.generate_spawn_points(Global.current_tile_map_manifest_data.map_size)

onready var setting :SettingData = Global.setting_data
onready var rng = RandomNumberGenerator.new()
onready var map_noise = OpenSimplexNoise.new()
onready var object_noise = OpenSimplexNoise.new()
onready var generation_seed = rand_range(-100, 100)

var nav_tiles :Dictionary
var nav :NavTileMap

func _ready():
	# Terrain
	map_noise.octaves = 2
	map_noise.period = 8.0
	map_noise.persistence = 0.5
	map_noise.lacunarity = 2.0

	# Objects
	object_noise.octaves = 2
	object_noise.period = 16.0
	object_noise.persistence = 0.5
	object_noise.lacunarity = 2.0
	
	Global.connect("on_setting_updated", self, "_on_setting_updated")
	
	var map_size :int = Global.current_tile_map_manifest_data.map_size
	ui.random.connect("pressed", self, "_on_random_button_press")
	ui.rebind_nav.connect("pressed", self, "_on_rebind_nav_press")
	ui.nav_toggle.connect("pressed", self, "_on_nav_toggle_button_press")
	
	ui.movable_camera_ui.target = movable_camera
	ui.movable_camera_ui.camera_limit_bound = Vector3(map_size, 0, map_size )
	ui.movable_camera_ui.detect_in_out = false
	
	ui.movable_camera_ui.move_speed = setting.camera_move_speed
	ui.movable_camera_ui.zoom_speed= setting.camera_zoom_speed
	
	ui.movable_camera_minimap.target = movable_camera
	ui.movable_camera_minimap.camera_limit_bound = Vector3(map_size, 0, map_size)
	ui.movable_camera_minimap.detect_in_out = false
	
	editable_tile_map.biom = 0
	editable_tile_map.tile_scenes = TileIndex.tiles
	editable_tile_map.load_data_map(Global.current_tile_map_file_data, true)
	
	ui.biom_buttons[0].disabled = true
	
	for idx in ui.biom_buttons.size():
		ui.biom_buttons[idx].connect("pressed", self, "_on_biom_button_press", [idx])
	
	
func _on_setting_updated(d :SettingData):
	ui.movable_camera_ui.move_speed = d.camera_move_speed
	ui.movable_camera_ui.zoom_speed= d.camera_zoom_speed
	
func _process(delta):
	var pos = movable_camera.global_transform.origin * Vector3(1,0,1)
	editable_tile_map.update_camera_location(Vector2(pos.x, pos.z).round())
	clickable_floor.translation = pos
	
	if ui.cam_rot_l.pressed:
		movable_camera.rotation_degrees.y -= setting.camera_rotation_speed * delta
		
	elif ui.cam_rot_r.pressed:
		movable_camera.rotation_degrees.y += setting.camera_rotation_speed * delta
	
	ui.minimap.rotation_rad = movable_camera.rotation.y
	ui.minimap.offset = Vector2(pos.x, pos.z) * 10
	
func randomize_map_data(untouch :Array = []):
	var map_data :TileMapFileData = Global.current_tile_map_file_data
	var blocked = []
	var waters = []
	
	generation_seed = rand_range(-100, 100)
	
	map_noise.seed = generation_seed
	rng.seed = generation_seed
	
	var trees = TileIndex.tile_names[TileIndex.trees]
	var rocks = TileIndex.tile_names[TileIndex.rocks]
	var rotates = TileIndex.tile_names[TileIndex.rotates]
	
	for i in map_data.tiles:
		var x :TileMapData = i
		x.scene_idx = TileIndex.tile_names[TileIndex.ground]
		
		if x.id in untouch:
			continue
			
		x.scene_idx = _get_tile_type(x.id)
		if x.scene_idx == TileIndex.tile_names[TileIndex.water]:
			waters.append(x.id)
			
		else:
			x.rotation_idx = Utils.get_random(rng, rotates)
			
			var value = object_noise.get_noise_2d(x.id.x, x.id.y)
			var tile_type :int = _get_tile_type(x.id)
			var density = 0.0
			
			if tile_type == TileIndex.tile_names[TileIndex.ground]:
				density = 0.75
			elif tile_type == TileIndex.tile_names[TileIndex.mud]:
				density = 0.55
			elif tile_type == TileIndex.tile_names[TileIndex.sand]:
				density = 0.20
				
			# Noise determines local density
			var chance = density * clamp((value + 0.5) / 1.5, 0.0, 1.0)
			
			if rng.randf() < chance:
				var valid = true
				for offset in TileMapUtils.ARROW_DIRECTIONS:
					if blocked.has(x.id + offset):
						valid = false
						break
						
				if valid:
					if rng.randf() < 0.75:
						x.scene_idx = Utils.get_random(rng, trees)
					else:
						x.scene_idx = Utils.get_random(rng, rocks)
						
					blocked.append(x.id)
				
	# rebind_nav(map_data.navigations[0], blocked, waters)
	
func refresh_map_nav_data(map_data :TileMapFileData):
	var blocked = []
	var waters = []
	
	var travesable = [
		TileIndex.tile_names[TileIndex.ground],
		TileIndex.tile_names[TileIndex.mud],
		TileIndex.tile_names[TileIndex.sand],
		TileIndex.tile_names[TileIndex.water]
	]
	
	for i in map_data.tiles:
		var x :TileMapData = i
		if not x.scene_idx in travesable:
			blocked.append(x.id)
			
		if x.scene_idx == TileIndex.tile_names[TileIndex.water]:
			waters.append(x.id)
			
	for i in map_data.navigations[0]:
		var _nav :NavigationData = i
		_nav.enable = not (i.id in blocked)
		_nav.weight = 1.0 if not (i.id in waters) else 2.0
		_nav.pos.y = -0.20 if i.id in waters else 0
		
func _get_tile_type(tile :Vector2) -> int:
	var value = map_noise.get_noise_2d(tile.x, tile.y)
	if value < -0.20:
		return TileIndex.tile_names[TileIndex.water]
	elif value < -0.15:
		return TileIndex.tile_names[TileIndex.sand]
	elif value < 0.0:
		return TileIndex.tile_names[TileIndex.mud]
		
	return TileIndex.tile_names[TileIndex.ground]
	
func display_selected_nav(layer_id :int):
	nav_tiles.clear()
	
	var items = []
	for i in highlights.get_children():
		highlights.remove_child(i)
		items.append(i)
		
	batch_despawner.start(items, 16)
	batch_spawner.start(Global.current_tile_map_file_data.navigations[layer_id], 16)
	
func display_untouch_tile():
	for i in spawn_tiles.get_children():
		spawn_tiles.remove_child(i)
		i.queue_free()
	
	for tile in untouch_tiles:
		var h = preload("res://assets/tile_highlight/spawn_tile.tscn").instance()
		spawn_tiles.add_child(h)
		h.translation = nav.get_pos_v3(tile) * 1.02
	
func _on_batch_spawner_on_spawn(n :NavigationData):
	var h = preload("res://assets/tile_highlight/tile_highlight.tscn").instance()
	highlights.add_child(h)
	h.data = n
	h.enable(n.enable)
	h.translation = n.pos * 1.02
	nav_tiles[n.id] = h
	
func _on_random_button_press():
	randomize_map_data(untouch_tiles)
	editable_tile_map.load_data_map(Global.current_tile_map_file_data, true)
	ui.minimap.load_data_map(Global.current_tile_map_file_data)
	ui.loading_screen.visible = true
	
func _on_rebind_nav_press():
	refresh_map_nav_data(Global.current_tile_map_file_data)
	editable_tile_map.load_data_map(Global.current_tile_map_file_data, true)
	ui.minimap.load_data_map(Global.current_tile_map_file_data)
	ui.loading_screen.visible = true
	
func _on_nav_toggle_button_press():
	highlights.visible = not highlights.visible
	spawn_tiles.visible = not highlights.visible
	ui.on_nav_toggle_pressed()
	
func _on_editable_tile_map_on_map_ready():
	nav = editable_tile_map.get_nav_tile_map()
	display_selected_nav(0)
	display_untouch_tile()
	ui.on_map_ready()
	
func _on_clickable_floor_on_floor_clicked(pos):
	var tile :TileMapData = editable_tile_map.get_closes_tile(pos)
	
func _on_ui_on_tile_card_dropped(posv2 :Vector2, tile_data :TileMapData):
	var posv3 = Utils.screen_to_world(get_viewport().get_camera(), posv2, false, 4)
	
	var tile :TileMapData = editable_tile_map.get_closes_tile(posv3)
	if tile.id in untouch_tiles and not tile_data.scene_idx in navigable_tiles:
		return
	
	tile_data.id = tile.id
	tile_data.pos = tile.pos
	
	editable_tile_map.update_spawned_tile(tile_data)
	
func _on_editable_tile_map_on_tile_updated(id, data, node):
	var enable_nav = data.scene_idx in navigable_tiles
	var is_water = data.scene_idx == TileIndex.tile_names[TileIndex.water]
	ui.minimap.update_spawned_tile(data)
	nav.enable_nav_tile(0, id, enable_nav)
	nav.set_nav_weight(0, id, 1.0 if not is_water else 2.0)
	
	nav_tiles[id].enable(enable_nav)
	
func _on_ui_on_nav_card_dropped(posv2, enable):
	var posv3 = Utils.screen_to_world(get_viewport().get_camera(), posv2, false, 4)
	var tile :TileMapData = editable_tile_map.get_closes_tile(posv3)
	if tile.id in untouch_tiles:
		return
		
	var is_water = tile.scene_idx == TileIndex.tile_names[TileIndex.water]
	nav.enable_nav_tile(0, tile.id, enable)
	nav.set_nav_weight(0, tile.id, 1.0 if not is_water else 2.0)
	
	nav_tiles[tile.id].enable(enable)
	
func _on_biom_button_press(idx):
	editable_tile_map.biom = idx
	editable_tile_map.load_data_map(Global.current_tile_map_file_data, true)
	
	ui.minimap.biom = idx
	ui.minimap.load_data_map(Global.current_tile_map_file_data)
	ui.loading_screen.visible = true
	
	for i in ui.biom_buttons.size():
		ui.biom_buttons[i].disabled = false
		
	ui.option_biom.visible = false
	ui.biom_buttons[idx].disabled = true



















