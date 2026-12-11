extends BaseData
class_name SettlementData

export var settlement_id :int
export var owner_id: int
export var settlement_name :String
export var buildings :Array # [ BuildingData ]
export var garrisons :Array # [ idx ]

func from_dictionary(_data:Dictionary):
	.from_dictionary(_data)
	settlement_id = _data['a']
	owner_id = _data['b']
	settlement_name = _data['c']
	
	buildings = []
	for i in _data['d']:
		var b = BuildingData.new()
		b.from_dictionary(i)
		buildings.append(b)
		
	garrisons = _data['e']

func to_dictionary() -> Dictionary :
	var _data :Dictionary = .to_dictionary()
	_data['a'] = settlement_id
	_data['b'] = owner_id
	_data['c'] = settlement_name
	
	_data['d'] = []
	for i in buildings:
		var b :BuildingData = i
		_data['d'].append(b.to_dictionary())
		
	_data['e'] = garrisons
	return _data
