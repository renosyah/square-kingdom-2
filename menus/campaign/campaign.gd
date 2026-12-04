extends Node

onready var tile_map = $editable_tile_map
onready var movable_camera = $movable_camera
onready var ui = $ui

onready var current_tile_map_file_data :TileMapFileData
onready var setting :SettingData = Global.setting_data
onready var map_size :int = 16

# Called when the node enters the scene tree for the first time.
func _ready():
	get_tree().set_quit_on_go_back(false)
	get_tree().set_auto_accept_quit(false)
	
	_setup_ui()
	_setup_map()

func _process(delta):
	var pos = movable_camera.translation * Vector3(1,0,1)
	tile_map.update_camera_location(Vector2(pos.x, pos.z))
		
	ui.minimap.rotation_rad = movable_camera.rotation.y
	ui.minimap.offset = Vector2(pos.x, pos.z) * 10
		
func _notification(what):
	match what:
		MainLoop.NOTIFICATION_WM_QUIT_REQUEST:
			on_back_pressed()
			return
			
		MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST: 
			on_back_pressed()
			return
			
func on_back_pressed():
	Global.change_scene("res://menus/main_menu/main_menu.tscn", true)
	
func _setup_ui():
	ui.movable_camera_ui.target = movable_camera
	ui.movable_camera_ui.camera_limit_bound = Vector3(map_size, 0, map_size)
	ui.movable_camera_ui.center_pos = tile_map.global_position
	ui.movable_camera_ui.move_speed = setting.camera_move_speed
	ui.movable_camera_ui.zoom_speed = setting.camera_zoom_speed
	
	ui.movable_camera_minimap.target = movable_camera
	ui.movable_camera_minimap.camera_limit_bound = Vector3(map_size, 0, map_size)
	ui.movable_camera_minimap.center_pos = tile_map.global_position
	
	movable_camera.translation = Vector3(0, 3, 0)
	movable_camera.rotation_degrees.y = 45
	
func _setup_map():
	_generate_map()
	
	tile_map.biom = 0
	tile_map.tile_scenes = TileIndex.tiles
	tile_map.load_data_map(current_tile_map_file_data)
	
	ui.minimap.biom = 0
	ui.minimap.tile_scenes = TileIndex.tiles2d
	ui.minimap.load_data_map(current_tile_map_file_data)

func _generate_map():
	current_tile_map_file_data = TileMapUtils.generate_empty_tile_map(map_size, 1)
		
	var blocked = []
	var _seed = rand_range(-100, 100)
	
	var rng = RandomNumberGenerator.new()
	rng.seed = _seed
	
	var noise = OpenSimplexNoise.new()
	noise.seed = _seed
	noise.octaves = 2
	noise.period = 8.0
	noise.persistence = 0.5
	noise.lacunarity = 2.0

	for i in current_tile_map_file_data.tiles:
		var x :TileMapData = i
		x.scene_idx = _get_tile_type(noise, x.id)
		if x.scene_idx == TileIndex.tile_names[TileIndex.water]:
			blocked.append(x.id)
	
func _get_tile_type(noise, tile :Vector2) -> int:
	var value = noise.get_noise_2d(tile.x, tile.y)
	if value < -0.15:
		return TileIndex.tile_names[TileIndex.water]
	elif value < -0.10:
		return TileIndex.tile_names[TileIndex.sand]
	elif value > 0.25:
		return TileIndex.tile_names[TileIndex.ground]
		
	return TileIndex.tile_names[TileIndex.sand]

	
func _on_editable_tile_map_on_map_ready():
	Global.hide_transition()
	
	var settlements = CampaignMapGeneration.generate_settlements(
		CampaignMapGeneration.convert_to_terrain_map(
			current_tile_map_file_data.tiles, 
			map_size
		)
	)
	for settlement in settlements:
		var old = tile_map.get_tile(settlement['position'])
		old.scene_idx = 12 # road
		tile_map.update_spawned_tile(old)
	
	
func _on_editable_tile_map_on_tile_updated(id, data, node):
	ui.minimap.update_spawned_tile(data)

