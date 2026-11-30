extends BaseTile

onready var mesh_instance = $MeshInstance
onready var non_visible_tile = $non_visible_tile

func _ready():
	match (biom):
		0:
			mesh_instance.set_surface_material(0, preload("res://scenes/tiles/materials/grass_material.tres"))
		1:
			mesh_instance.set_surface_material(0, preload("res://scenes/tiles/materials/desert.tres"))
		2:
			mesh_instance.set_surface_material(0, preload("res://scenes/tiles/materials/snow.tres"))
			
func set_visibility(visible :bool):
	.set_visibility(visible)
	
	mesh_instance.visible = visible
	non_visible_tile.visible = not visible
