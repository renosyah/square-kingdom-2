extends Node

onready var settlement :CampaignMapSettlement = CampaignMapSettlement.new()
onready var tree :CampaignMapTree = CampaignMapTree.new()
onready var companyTool :CampaignCompanyTool = CampaignCompanyTool.new()

func _ready():
	noise.octaves = 2
	noise.period = 8.0
	noise.persistence = 0.5
	noise.lacunarity = 2.0
	
	generate_grand_map()

##########################################  selected map  ############################################

var map_seed :int = rand_range(-100, 100)
var rng = RandomNumberGenerator.new()
var map_data :CampaignMapData = CampaignMapData.new()
var noise = OpenSimplexNoise.new()

func generate_grand_map():
	rng.seed = map_seed
	noise.seed = map_seed
	
	map_data.manifest_data = TileMapFileManifest.new()
	map_data.manifest_data.map_size = 16
	
	map_data.file_data = TileMapUtils.generate_empty_tile_map(
		map_data.manifest_data.map_size, 1
	)
	var blocked = []
	
	for i in map_data.file_data.tiles:
		var x :TileMapData = i
		x.scene_idx = _get_tile_type(noise, x.id)
		if x.scene_idx == TileIndex.tile_names[TileIndex.water]:
			blocked.append(x.id)
			
	var terrain_map = CampaignUtils.convert_to_terrain_map(
		map_data.file_data.tiles, 
		map_data.manifest_data.map_size
	)
	
	map_data.settlements = settlement.generate_settlements(terrain_map)
	map_data.trees = tree.generate_trees(rng, terrain_map, map_data.settlements)
	
func _get_tile_type(noise, tile :Vector2) -> int:
	var value = noise.get_noise_2d(tile.x, tile.y)
	if value < -0.20:
		return TileIndex.tile_names[TileIndex.water]
	elif value < -0.18:
		return TileIndex.tile_names[TileIndex.sand]
	elif value > 0.10:
		return TileIndex.tile_names[TileIndex.ground]
		
	return TileIndex.tile_names[TileIndex.sand]






