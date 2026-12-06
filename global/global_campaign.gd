extends Node

func _ready():
	create_tile_map()

##########################################  selected map  ############################################

var current_tile_map_manifest_data :TileMapFileManifest
var current_tile_map_file_data :TileMapFileData
var current_tile_map_settlements :Array
var current_tile_map_trees :Array

func create_tile_map():
	var _seed = rand_range(-100, 100)
	current_tile_map_manifest_data = TileMapFileManifest.new()
	current_tile_map_manifest_data.map_size = 16
	
	current_tile_map_file_data = TileMapUtils.generate_empty_tile_map(
		current_tile_map_manifest_data.map_size, 1
	)
	var blocked = []
	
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
			
	var terrain_map = CampaignMapGeneration.convert_to_terrain_map(
		current_tile_map_file_data.tiles, 
		current_tile_map_manifest_data.map_size
	)
	
	create_settlements(terrain_map)
	create_trees(terrain_map, current_tile_map_settlements, _seed)
	
func _get_tile_type(noise, tile :Vector2) -> int:
	var value = noise.get_noise_2d(tile.x, tile.y)
	if value < -0.15:
		return TileIndex.tile_names[TileIndex.water]
	elif value < -0.10:
		return TileIndex.tile_names[TileIndex.sand]
	elif value > 0.25:
		return TileIndex.tile_names[TileIndex.ground]
		
	return TileIndex.tile_names[TileIndex.sand]
	
func create_settlements(terrain_map):
	current_tile_map_settlements = CampaignMapGeneration.generate_settlements(terrain_map)
	
func create_trees(terrain_map, settlements, _seed):
	var rng = RandomNumberGenerator.new()
	rng.seed = _seed
	
	var trees_idx = TileIndex.tile_names[TileIndex.trees]
	var cmt = CampaignMapTree.new()
	current_tile_map_trees = cmt.generate_trees(rng, terrain_map, settlements)





