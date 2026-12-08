extends Node
class_name CampaignCompanyTool

# Company types
const TYPE_SPEAR = "spear"
const TYPE_SPEAR_CAV = "spear-cav"
const TYPE_SWORD = "sword"
const TYPE_SWORD_CAV = "sword-cav"
const TYPE_RANGE = "range"
const TYPE_RANGE_CAV = "range-cav"
const TYPE_SIEGE = "siege"

export var existings :Array = []

# Available company numbers
var company_number_pool := []

func _ready():
	# Initialize number pool: 1 to 100
	for i in range(1, 101):
		if i in existings:
			continue
			
		company_number_pool.append(i)

func generate_company() -> Dictionary:
	if company_number_pool.empty():
		return {}

	# Pick and remove an unused number
	var pool_index = randi() % company_number_pool.size()
	var company_number = company_number_pool[pool_index]
	company_number_pool.remove(pool_index)

	# Random company type
	var types = [
		TYPE_SPEAR,
		TYPE_SPEAR_CAV,
		TYPE_SWORD,
		TYPE_SWORD_CAV,
		TYPE_RANGE,
		TYPE_RANGE_CAV,
		TYPE_SIEGE
	]

	var company_type = types[randi() % types.size()]

	# Generate name
	var company_name = "%s %s Company" % [
		get_ordinal(company_number),
		get_company_type_name(company_type)
	]

	return {
		"name": company_name,
		"type": company_type
	}


func get_company_type_name(type: String) -> String:
	match type:
		TYPE_SPEAR:
			return "Spear"
		TYPE_SPEAR_CAV:
			return "Spear Cavalry"
		TYPE_SWORD:
			return "Sword"
		TYPE_SWORD_CAV:
			return "Sword Cavalry"
		TYPE_RANGE:
			return "Archer"
		TYPE_RANGE_CAV:
			return "Archer Cavalry"
		TYPE_SIEGE:
			return "Siege"
	return "Unknown"


func get_ordinal(number: int) -> String:
	var suffix = "th"
	var last_two = number % 100
	
	if last_two < 11 or last_two > 13:
		match number % 10:
			1:
				suffix = "st"
			2:
				suffix = "nd"
			3:
				suffix = "rd"
				
	return str(number) + suffix
