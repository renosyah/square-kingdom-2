extends BaseData
class_name CompanyData

export var company_id :int
export var owner_id: int
export var company_name :String
export var company_icon_idx :int
export var company_color_idx: int
export var unit_scene_idx :int

export var squads :Array # [ idx ]
export var cards :Array # [ ArmyCardData ]
export var veterancies :Array # [ idx ]

func from_dictionary(_data:Dictionary):
	.from_dictionary(_data)
	company_id = _data['a']
	owner_id = _data['b']
	company_name = _data['c']
	company_icon_idx = _data['d']
	company_color_idx = _data['e']
	unit_scene_idx = _data['f']
	squads = _data['g']
	
	cards = []
	for i in _data['h']:
		var c = ArmyCardData.new()
		c.from_dictionary(i)
		cards.append(c)
		
	veterancies = _data['i']

func to_dictionary() -> Dictionary :
	var _data :Dictionary = .to_dictionary()
	_data['a'] = company_id
	_data['b'] = owner_id
	_data['c'] = company_name
	_data['d'] = company_icon_idx
	_data['e'] = company_color_idx
	_data['f'] = unit_scene_idx
	_data['g'] = squads
	
	_data['h'] = []
	for i in cards:
		var c :ArmyCardData = i
		_data['h'].append(c.to_dictionary())
		
	_data['i'] = veterancies
	return _data
