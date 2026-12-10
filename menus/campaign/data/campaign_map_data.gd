extends BaseData
class_name CampaignMapData

var campaign_name :String

# map data
var map_size :int
var map_file_path :String
var file_data :TileMapFileData
var trees :Dictionary # [ Vector2:Dictionary ]

# factions
var factions :Array # [ FactionData ]
var faction_relations :Array # [ FactionRelationData ]

# settlement
var settlements :Dictionary # [ Vector2:SettlementData ]
var settlement_owners :Dictionary # { settlement_id : faction_id }

# armies
var current_squads :Array # [ SquadData ] 
var companies :Array # [ CompanyData ]
var company_owners :Dictionary # {company_id : faction_id}

func from_dictionary(_data:Dictionary):
	.from_dictionary(_data)
	
	campaign_name = _data["b"]
	
	# map data
	map_size = _data["c"]
	map_file_path = _data["d"]
	
	# not convetional
	# file_data = _data["e"]
	trees = _data["f"]

	factions = _data["g"]
	faction_relations = _data["h"]

	settlements = _data["i"]
	settlement_owners = _data["j"]

	current_squads = _data["k"]
	companies = _data["l"]
	company_owners = _data["m"]

func to_dictionary() -> Dictionary :
	var _data :Dictionary = .to_dictionary()
	_data["b"] = campaign_name
	
	# map data
	_data["c"] = map_size
	_data["d"] = map_file_path
	
	# not convetional
	#_data["e"] = file_data
	
	_data["f"] = trees

	_data["g"] = factions
	_data["h"] = faction_relations

	_data["i"] = settlements
	_data["j"] = settlement_owners 

	_data["k"] = current_squads
	_data["l"] = companies
	_data["m"] = company_owners
	
	return _data
