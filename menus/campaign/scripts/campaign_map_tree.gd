extends Node
class_name CampaignMapTree

export var forest_count = 22
export var trees_per_forest = 8
export var forest_radius = 3
export var isolated_tree_chance = 0.08

func generate_trees(rng: RandomNumberGenerator, terrain_map: Array, settlements: Array) -> Array:
	rng.randomize()

	var trees = []
	var height = terrain_map.size()
	var width = terrain_map[0].size()

	var settlement_positions = []

	for settlement in settlements:
		settlement_positions.append(settlement.position)

	# Generate forest clusters.
	for i in range(forest_count):
		var center = _get_random_green_tile(
			rng,
			terrain_map,
			settlement_positions
		)

		if center == null:
			continue

		for j in range(trees_per_forest):
			var offset = Vector2(
				rng.randi_range(-forest_radius, forest_radius),
				rng.randi_range(-forest_radius, forest_radius)
			)

			var pos = center + offset

			if not _is_valid_tree_position(
				terrain_map, pos, settlement_positions
			):
				continue

			if _is_tree_occupied(trees, pos):
				continue

			trees.append({
				"position": pos,
				"type": rng.randi_range(0, 2)
			})

	# Generate isolated trees.
	for y in range(height):
		for x in range(width):
			if rng.randf() > isolated_tree_chance:
				continue

			var pos = Vector2(
				x - int(width / 2),
				y - int(height / 2)
			)

			if not _is_valid_tree_position(
				terrain_map, pos, settlement_positions
			):
				continue

			if _is_tree_occupied(trees, pos):
				continue

			trees.append({
				"position": pos,
				"type": rng.randi_range(0, 2)
			})

	return trees


func _get_random_green_tile(
		rng: RandomNumberGenerator,
		terrain_map: Array,
		settlement_positions: Array):

	var candidates = []
	var height = terrain_map.size()
	var width = terrain_map[0].size()

	for y in range(height):
		for x in range(width):
			if terrain_map[y][x] != TileIndex.tile_names[TileIndex.ground]:
				continue

			var pos = Vector2(
				x - int(width / 2),
				y - int(height / 2)
			)

			if _near_settlement(pos, settlement_positions, 3):
				continue

			candidates.append(pos)

	if candidates.empty():
		return null

	return candidates[rng.randi_range(0, candidates.size() - 1)]


func _is_valid_tree_position(
		terrain_map: Array,
		pos: Vector2,
		settlement_positions: Array) -> bool:

	var width = terrain_map[0].size()
	var height = terrain_map.size()

	var x = int(pos.x + width / 2)
	var y = int(pos.y + height / 2)

	if x < 0 or y < 0 or x >= width or y >= height:
		return false

	if terrain_map[y][x] != TileIndex.tile_names[TileIndex.ground]:
		return false

	if _near_settlement(pos, settlement_positions, 3):
		return false

	return true


func _near_settlement(
		pos: Vector2,
		settlement_positions: Array,
		distance: float) -> bool:

	for settlement_pos in settlement_positions:
		if pos.distance_squared_to(settlement_pos) < distance * distance:
			return true

	return false


func _is_tree_occupied(trees: Array, pos: Vector2) -> bool:
	for tree in trees:
		if tree.position == pos:
			return true

	return false
