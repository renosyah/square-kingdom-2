extends Node
class_name TileVisibilityManager

# Tile and all units observing them
var _tile_map_visibility : Dictionary = {} # {Vector2: [BaseTileUnit]}

# Tracks visibility changes from the latest update
var _tile_map_visibility_update : Dictionary = {
	"observed": [],
	"unobserved": []
}


# Register
func update_observe_position(unit, old_tiles : Array, new_tiles : Array) -> Dictionary:
	return _update_observe_position(unit, old_tiles, new_tiles)


func add_observe_position(unit, tiles : Array):
	_add_observe_position(unit, tiles)


func remove_observe_position(unit, tiles : Array):
	_remove_observe_position(unit, tiles)


func is_position_observe(tile : Vector2) -> bool:
	if not _tile_map_visibility.has(tile):
		return false

	return not _tile_map_visibility[tile].empty()


# Update observation position and return visibility changes
func _update_observe_position(unit, old_tiles : Array, new_tiles : Array) -> Dictionary:

	var affected_tiles := []

	# Collect unique affected tiles
	for tile in old_tiles + new_tiles:
		if not affected_tiles.has(tile):
			affected_tiles.append(tile)

	# Record previous visibility
	var previous_visibility := {}

	for tile in affected_tiles:
		previous_visibility[tile] = is_position_observe(tile)

	# Apply observation changes
	_remove_observe_position(unit, old_tiles)
	_add_observe_position(unit, new_tiles)

	# Reset update data
	_tile_map_visibility_update = {
		"observed": [],
		"unobserved": []
	}

	# Detect visibility transitions
	for tile in affected_tiles:

		var was_observed : bool = previous_visibility[tile]
		var is_observed : bool = is_position_observe(tile)

		if not was_observed and is_observed:
			_tile_map_visibility_update["observed"].append(tile)

		elif was_observed and not is_observed:
			_tile_map_visibility_update["unobserved"].append(tile)

	return _tile_map_visibility_update


# Add observer to tiles
func _add_observe_position(unit, tiles : Array):
	for key in tiles:

		if not _tile_map_visibility.has(key):
			continue

		if _tile_map_visibility[key].has(unit):
			continue

		_tile_map_visibility[key].append(unit)


# Remove observer from tiles
func _remove_observe_position(unit, tiles : Array):
	for key in tiles:

		if not _tile_map_visibility.has(key):
			continue

		if not _tile_map_visibility[key].has(unit):
			continue

		_tile_map_visibility[key].erase(unit)

		
func init_position(size :int):
	# initiated empty positions
	var tiles :Array = TileMapUtils.get_adjacent_tiles(
		TileMapUtils.get_directions(),
		Vector2.ZERO, size
	) + [Vector2.ZERO]
	
	for id in tiles:
		_tile_map_visibility[id] = []
