extends Node
class_name CampaignUtils

static func convert_to_terrain_map(tiles: Array, map_size: int) -> Array:
	var dimension = map_size * 2 + 1
	var terrain_map = []

	for y in range(dimension):
		var row = []
		for x in range(dimension):
			row.append(-1)
		terrain_map.append(row)
		
	# Populate using tile coordinates.
	for i in tiles:
		var tile :TileMapData = i
		
		var x = int(tile.id.x) + map_size
		var y = int(tile.id.y) + map_size
		
		terrain_map[y][x] = tile.scene_idx

	return terrain_map
	
