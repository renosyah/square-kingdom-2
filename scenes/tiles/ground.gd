extends BaseTile

onready var mesh_instance = $MeshInstance

func _ready():
	mesh_instance.set_layer_mask_bit(1, true)
	
	match (biom):
		0:
			mesh_instance.set_surface_material(0, preload("res://scenes/tiles/materials/grass_material.tres"))
		1:
			mesh_instance.set_surface_material(0, preload("res://scenes/tiles/materials/desert.tres"))
		2:
			mesh_instance.set_surface_material(0, preload("res://scenes/tiles/materials/snow.tres"))
			
func set_visibility(visible :bool):
	.set_visibility(visible)
	
	mesh_instance.set_layer_mask_bit(0, visible)
