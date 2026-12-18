extends Resource
class_name NavigationData

var id :Vector2
var pos :Vector3

# store only array of id for AStar2D navigation
# want Vector2 ? get it from AStar2D.get_point_position()
var neighbor_mode :int # 0:TileMapUtils.get_directions(), 1:TileMapUtils.ARROW_DIRECTIONS
var navigation_id :int
var enable: bool
var weight :float

func from_dictionary(_data : Dictionary):
	navigation_id = _data.get("a", 0)
	id = _data.get("b", Vector2.ZERO)
	enable =_data.get("c", true)
	pos = _data.get("d", Vector3.ZERO)
	neighbor_mode = _data.get("e", 1)
	weight = _data.get("f", 1.0)
	
func to_dictionary() -> Dictionary :
	var data :Dictionary = {}
	data["a"] = navigation_id
	data["b"] = id
	data["c"] = enable
	data["d"] = pos
	data["e"] = neighbor_mode
	data["f"] = weight
	return data
