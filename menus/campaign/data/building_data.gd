extends BaseData
class_name BuildingData

export var building_id :int
export var building_name :String
export var picture :int # idx to asset
export var cost :int
export var turn_cost :int
export var in_queue :bool

func from_dictionary(_data:Dictionary):
	.from_dictionary(_data)
	building_id = _data['a']
	building_name = _data['b']
	picture = _data['c']
	cost = _data['d']
	turn_cost = _data['e']
	in_queue = _data['f']

func to_dictionary() -> Dictionary :
	var _data :Dictionary = .to_dictionary()
	_data['a'] = building_id
	_data['b'] = building_name
	_data['c'] = picture
	_data['d'] = cost
	_data['e'] = turn_cost
	_data['f'] = in_queue
	return _data
