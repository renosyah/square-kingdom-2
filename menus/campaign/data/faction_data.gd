extends BaseData
class_name FactionData

const diplomacy_relation_neutral = 0
const diplomacy_relation_peace = 1
const diplomacy_relation_war = 2

export var faction_id :int
export var faction_name :String
export var faction_icon_idx :int
export var faction_color_idx: int
export var is_player :bool
export var treasury :int

# {relation : [ faction_id ]}
var diplomacies :Dictionary

func from_dictionary(_data:Dictionary):
	.from_dictionary(_data)
	faction_id = _data['a']
	faction_name = _data['b']
	faction_icon_idx = _data['c']
	faction_color_idx = _data['d']
	is_player = _data['e']
	treasury = _data['f']
	diplomacies = _data['g']

func to_dictionary() -> Dictionary :
	var _data :Dictionary = .to_dictionary()
	_data['a'] = faction_id
	_data['b'] = faction_name
	_data['c'] = faction_icon_idx
	_data['d'] = faction_color_idx
	_data['e'] = is_player
	_data['f'] = treasury
	_data['g'] = diplomacies
	return _data
