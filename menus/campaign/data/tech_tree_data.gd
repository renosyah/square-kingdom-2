extends BaseData
class_name TechTreeData

export var tech_id :int
export var tech_name :String
export var turn_cost :int
export var in_queue :bool
export var locked :bool

func from_dictionary(_data:Dictionary):
	.from_dictionary(_data)
	tech_id = _data['a']
	tech_name = _data['b']
	turn_cost = _data['c']
	in_queue = _data['d']
	locked = _data['e']
	
func to_dictionary() -> Dictionary :
	var _data :Dictionary = .to_dictionary()
	_data['a'] = tech_id
	_data['b'] = tech_name
	_data['c'] = turn_cost
	_data['d'] = in_queue
	_data['e'] = locked
	return _data
