extends Node

const settlement_scene = preload("res://menus/campaign/scenes/settlement.tscn")

onready var movable_camera = $movable_camera
onready var tile_map = $editable_tile_map
onready var ui = $ui

onready var setting :SettingData = Global.setting_data
onready var current_campaign :CampaignData = GlobalCampaign.current_campaign

var villages :Array = []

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
	var map_size = current_campaign.map_size
	ui.movable_camera_ui.target = movable_camera
	ui.movable_camera_ui.camera_limit_bound = Vector3(map_size, 0, map_size)
	ui.movable_camera_ui.center_pos = tile_map.global_position
	ui.movable_camera_ui.move_speed = setting.camera_move_speed
	ui.movable_camera_ui.zoom_speed = setting.camera_zoom_speed
	
	ui.movable_camera_minimap.target = movable_camera
	ui.movable_camera_minimap.camera_limit_bound = Vector3(map_size, 0, map_size)
	ui.movable_camera_minimap.center_pos = tile_map.global_position
	
	movable_camera.translation = Vector3(0, 3, 0)
	
func _setup_map():
	set_process(false)
	
	for i in villages:
		i.queue_free()
		
	villages.clear()
	
	tile_map.biom = 0
	tile_map.tile_scenes = TileIndex.tiles
	tile_map.load_data_map(current_campaign.file_data)
	
	ui.minimap.tile_rotation_degree = 0
	ui.minimap.biom = 0
	ui.minimap.tile_scenes = TileIndex.tiles2d
	ui.minimap.load_data_map(current_campaign.file_data)

func _on_editable_tile_map_on_map_ready():
	Global.hide_transition()
	set_process(true)
	
	for id in current_campaign.settlements.keys():
		var old = tile_map.get_tile(id)
		old.scene_idx = 15
		tile_map.update_spawned_tile(old)
		
		var tile = tile_map.get_tile_instance(id)
		var settlement = settlement_scene.instance()
		add_child(settlement)
		settlement.translation = tile.translation
		villages.append(settlement)
		
	for id in current_campaign.trees.keys():
		var old = tile_map.get_tile(id)
		old.scene_idx = current_campaign.trees[id]
		tile_map.update_spawned_tile(old)
		
func _on_editable_tile_map_on_tile_updated(id, data, node):
	ui.minimap.update_spawned_tile(data)

func _on_ui_back():
	on_back_pressed()

func _on_ui_generate():
	GlobalCampaign.generate_grand_map()
	_setup_map()

func _on_ui_create():
	yield(GlobalCampaign.save_campaign_tile_map_data(GlobalCampaign.current_campaign), "completed")
	GlobalCampaign.campaign_saves.append(GlobalCampaign.current_campaign)
	yield(GlobalCampaign.save_campaign_saves(), "completed")
	Global.change_scene("res://menus/campaign/menus/gameplay/gameplay.tscn", true)




















