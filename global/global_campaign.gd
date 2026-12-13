extends Node

var map_seed :int = rand_range(-100, 100)
var noise = OpenSimplexNoise.new()
var rng = RandomNumberGenerator.new()

func _ready():
	noise.octaves = 2
	noise.period = 8.0
	noise.persistence = 0.5
	noise.lacunarity = 2.0
	
	SaveLoad.ensure_dir("user://%s/" % campaign_dir)
	
	init_save_load()
	load_campaign_saves()
	
##########################################  load save  ############################################
var save_load_map :SaveLoadImproved

func init_save_load():
	save_load_map = preload("res://addons/save_load/save_load_improve.tscn").instance()
	add_child(save_load_map)
	
##########################################  campaign data  ############################################
const campaign_dir = "campaign"
var campaign_saves :Array = [] # [ CampaignData ]

func load_campaign_saves():
	campaign_saves = []
	
	var path = "%s/%s" %[campaign_dir, "campaign.dat"]
	save_load_map.load_data_async(path, true)
	var results = yield(save_load_map,"load_done")
	
	if not results[0]:
		return save_campaign_saves()
		
	for i in results[1]:
		var data :CampaignData = CampaignData.new()
		data.from_dictionary(i)
		campaign_saves.append(data)
		
func save_campaign_saves():
	var datas :Array = []
	
	for i in campaign_saves:
		var data :CampaignData = i
		datas.append(data.to_dictionary())
		
	var path = "%s/%s" %[campaign_dir, "campaign.dat"]
	save_load_map.save_data_async(path, datas, true)
	yield(save_load_map,"save_done")
	
##########################################  campaign map ############################################

onready var settlement :CampaignMapSettlement = CampaignMapSettlement.new()
onready var tree :CampaignMapTree = CampaignMapTree.new()
onready var current_campaign :CampaignData = CampaignData.new()

func create_campaign():
	current_campaign = CampaignData.new()
	current_campaign.campaign_id = Utils.create_unique_id()
	current_campaign.campaign_name = '%s %s' % [RandomNameGenerator.generate_name(), RandomNameGenerator.generate_name()]
	current_campaign.faction_icon_idx = randi() % CampaignIndex.faction_icons.size()
	current_campaign.faction_color_idx = randi() % EntityIndex.player_colors.size()
	
	var f = FactionData.new()
	f.faction_id = 1
	f.faction_name = current_campaign.campaign_name
	f.faction_icon_idx = current_campaign.faction_icon_idx
	f.faction_color_idx = current_campaign.faction_color_idx
	f.is_player = true
	f.treasury = 5000
	current_campaign.factions.append(f)
	
	for i in [2,3,4]:
		var fa = FactionData.new()
		fa.faction_id = i 
		fa.faction_name = '%s %s' % [RandomNameGenerator.generate_name(), RandomNameGenerator.generate_name()]
		fa.faction_icon_idx = randi() % CampaignIndex.faction_icons.size()
		fa.faction_color_idx = randi() % EntityIndex.player_colors.size()
		fa.is_player = false
		fa.treasury = 5000
		current_campaign.factions.append(fa)
	
	generate_grand_map()

func load_campaign_tile_map_data(data :CampaignData):
	data.file_data = TileMapFileData.new()
	
	save_load_map.load_data_async(data.map_file_path, true)
	var results = yield(save_load_map,"load_done")
	
	if not results[0]:
		return
		
	data.file_data.from_dictionary(results[1])
	
func save_campaign_tile_map_data(data :CampaignData):
	SaveLoad.ensure_dir("user://%s/%s/" % [campaign_dir, data.campaign_id])
	
	data.map_file_path = "%s/%s/map.dat" % [campaign_dir, data.campaign_id]
	save_load_map.save_data_async(data.map_file_path, data.file_data.to_dictionary(), true)
	yield(save_load_map,"save_done")
	
func delete_campaign(idx :int):
	var data :CampaignData = campaign_saves[idx]
	var path = "%s/%s/" % [campaign_dir, data.campaign_id]
	SaveLoad.delete_save(path, true)
	campaign_saves.remove(idx)
	yield(save_campaign_saves(),"completed")
	
func generate_grand_map():
	var blocked = []
	current_campaign.settlements.clear()
	current_campaign.trees.clear() 
	
	rng.seed = map_seed
	noise.seed = map_seed
	current_campaign.map_size = 16
	
	current_campaign.file_data = TileMapUtils.generate_empty_tile_map(
		current_campaign.map_size, 1
	)
	
	for i in current_campaign.file_data.tiles:
		var x :TileMapData = i
		x.scene_idx = _get_tile_type(x.id)
		if x.scene_idx == TileIndex.tile_names[TileIndex.water]:
			blocked.append(x.id)
			
	for i in current_campaign.file_data.navigations[0]:
		i.enable = not (i.id in blocked)
		
	var terrain_map = CampaignUtils.convert_to_terrain_map(
		current_campaign.file_data.tiles, 
		current_campaign.map_size
	)
	
	var settlements = settlement.generate_settlements(terrain_map)
	for settlement in settlements:
		var s :SettlementData = SettlementData.new()
		current_campaign.settlements[settlement['position']] = s
	
	var trees_idx = [13, 14]
	var trees = tree.generate_trees(rng, terrain_map, settlements)
	for tree in trees:
		current_campaign.trees[tree['position']] = trees_idx.pick_random()
		
func _get_tile_type(tile :Vector2) -> int:
	var value = noise.get_noise_2d(tile.x, tile.y)
	if value < -0.20:
		return TileIndex.tile_names[TileIndex.water]
	elif value < -0.18:
		return TileIndex.tile_names[TileIndex.sand]
	elif value > 0.10:
		return TileIndex.tile_names[TileIndex.ground]
		
	return TileIndex.tile_names[TileIndex.sand]






