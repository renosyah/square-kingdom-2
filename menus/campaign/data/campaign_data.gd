extends BaseData
class_name CampaignData

export var campaign_id :String
export var campaign_name :String
export var faction_icon_idx :int
export var faction_color_idx: int

# map data
export var map_size :int
export var map_file_path :String

var file_data :TileMapFileData

# decorations
var trees :Dictionary # { Vector2:scene_idx }

# factions
var factions :Array # [ FactionData ]

# settlement
var settlements :Dictionary # [ Vector2:SettlementData ]

# squad pools
var current_squads :Array # [ SquadData ] 

# companies / armies
var companies :Dictionary # [ Vector2:CompanyData ]

# tech tree
var tech_trees :Array # [ TechTreeData ]


func from_dictionary(_data:Dictionary):
	.from_dictionary(_data)
	
	campaign_id = _data["0"]
	campaign_name = _data["a"]
	faction_icon_idx = _data["a1"]
	faction_color_idx = _data["a2"]
	
	map_size = _data["b"]
	map_file_path = _data["c"]
	trees = _data["d"]
	
	factions = []
	for i in _data["e"]:
		var f = FactionData.new()
		f.from_dictionary(i)
		factions.append(f)
		
	settlements = {}
	for id in _data["f"].keys():
		var s = SettlementData.new()
		s.from_dictionary(_data["f"][id])
		settlements[id] = s
		
	current_squads = []
	for i in _data["g"]:
		var s = SquadData.new()
		s.from_dictionary(i)
		current_squads.append(s)
		
	companies = {}
	for id in _data["h"].keys():
		var c = CompanyData.new()
		c.from_dictionary(_data["h"][id])
		companies[id] = c
		
	tech_trees = []
	for i in _data["i"]:
		var t = TechTreeData.new()
		t.from_dictionary(i)
		tech_trees.append(t)
	

func to_dictionary() -> Dictionary :
	var _data :Dictionary = .to_dictionary()
	_data["0"] = campaign_id
	
	_data["a"] = campaign_name
	_data["a1"] = faction_icon_idx
	_data["a2"] = faction_color_idx
	
	_data["b"] = map_size
	_data["c"] = map_file_path
	_data["d"] = trees
	
	_data["e"] = []
	for i in factions:
		var f:FactionData = i
		_data["e"].append(f.to_dictionary())
		
	_data["f"] = {}
	for id in settlements.keys():
		var s :SettlementData = settlements[id]
		_data["f"][id] = s.to_dictionary()
		
	_data["g"] = []
	for i in current_squads:
		var s :SquadData = i
		_data["g"].append(s.to_dictionary())
		
	_data["h"] = {}
	for id in companies.keys():
		var c :CompanyData = companies[id]
		_data["h"][id] = c.to_dictionary()
		
	_data["i"] = []
	for i in tech_trees:
		var t :TechTreeData = i
		_data["i"].append(t.to_dictionary())
		
	return _data
