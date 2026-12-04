extends Node
class_name CampaignMapGeneration

const CITY = "city"
const VILLAGE = "village"
const FORT = "fort"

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
	
static func generate_settlements(terrain_map: Array) -> Array:
	var settlements = []
	var occupied = []

	# Place important settlements first.
	_place_multiple(terrain_map, CITY, 3, 5, occupied, settlements)
	_place_multiple(terrain_map, VILLAGE, 5, 3, occupied, settlements)
	_place_multiple(terrain_map, FORT, 4, 4, occupied, settlements)

	return settlements


static func _place_multiple(terrain_map: Array, kind: String,
		amount: int, min_distance: int,
		occupied: Array, settlements: Array) -> void:

	for i in range(amount):
		var location = _find_best_location(
			terrain_map, kind, occupied, min_distance
		)

		if location.empty():
			print("Could not place: ", kind)
			break

		occupied.append(location.position)
		settlements.append(location)


static func _find_best_location(terrain_map: Array, kind: String,
		occupied: Array, min_distance: int) -> Dictionary:

	var height = terrain_map.size()
	var width = terrain_map[0].size()

	var best_location = {}
	var best_score = -999999.0

	for y in range(height):
		for x in range(width):
			var pos = Vector2(
				x - int(width / 2),
				y - int(height / 2)
			)
			var terrain = terrain_map[y][x]

			# Water cannot hold settlements.
			if terrain == TileIndex.tile_names[TileIndex.water]:
				continue

			# Enforce spacing from existing settlements.
			if not _has_enough_distance(pos, occupied, min_distance):
				continue

			var info = _analyze_tile(terrain_map, x, y)

			if not _is_valid_location(kind, info):
				continue

			var score = _calculate_score(kind, terrain, info)

			# Small random factor to avoid identical maps.
			score += rand_range(0.0, 1.0)

			if score > best_score:
				best_score = score
				best_location = {
					"position": pos,
					"type": kind,
					"is_port": info.is_coastal
				}

	return best_location


static func _analyze_tile(terrain_map: Array, x: int, y: int) -> Dictionary:
	var width = terrain_map[0].size()
	var height = terrain_map.size()

	var land_neighbors = 0
	var green_neighbors = 0
	var water_neighbors = 0
	var is_coastal = false

	# Eight surrounding tiles.
	for oy in range(-1, 2):
		for ox in range(-1, 2):
			if ox == 0 and oy == 0:
				continue

			var nx = x + ox
			var ny = y + oy

			if nx < 0 or ny < 0 or nx >= width or ny >= height:
				continue

			var terrain = terrain_map[ny][nx]

			if terrain == TileIndex.tile_names[TileIndex.ground] or terrain == TileIndex.tile_names[TileIndex.sand]:
				land_neighbors += 1

				if terrain == TileIndex.tile_names[TileIndex.ground]:
					green_neighbors += 1

	# Four cardinal neighbors determine coastal access.
	var cardinal = [
		Vector2(0, -1),
		Vector2(0, 1),
		Vector2(-1, 0),
		Vector2(1, 0)
	]

	for offset in cardinal:
		var nx = x + int(offset.x)
		var ny = y + int(offset.y)

		if nx < 0 or ny < 0 or nx >= width or ny >= height:
			continue

		if terrain_map[ny][nx] == TileIndex.tile_names[TileIndex.water]:
			water_neighbors += 1
			is_coastal = true

	return {
		"land_neighbors": land_neighbors,
		"green_neighbors": green_neighbors,
		"water_neighbors": water_neighbors,
		"is_coastal": is_coastal
	}


static func _is_valid_location(kind: String, info: Dictionary) -> bool:
	var land = info.land_neighbors
	var coastal = info.is_coastal

	match kind:
		CITY:
			if coastal:
				return land >= 3
			return land >= 5

		VILLAGE:
			if coastal:
				return land >= 1
			return land >= 2

		FORT:
			return not coastal and land >= 3

	return false


static func _calculate_score(kind: String, terrain: int,
		info: Dictionary) -> float:

	var score = 0.0

	# Prefer locations with more surrounding land.
	score += info.land_neighbors * 2.0

	# Green surroundings are generally more suitable.
	score += info.green_neighbors * 1.0

	# Slight terrain preference.
	if terrain == TileIndex.tile_names[TileIndex.ground]:
		score += 2.0

	# Ports receive a small preference for coastal access.
	if info.is_coastal and kind != FORT:
		score += 2.0

	return score


static func _has_enough_distance(pos: Vector2, occupied: Array,
		min_distance: int) -> bool:

	for other in occupied:
		if pos.distance_squared_to(other) < min_distance * min_distance:
			return false

	return true
