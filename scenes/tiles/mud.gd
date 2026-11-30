extends BaseTile

onready var mesh_instance = $MeshInstance
onready var non_visible_tile = $non_visible_tile

func set_visibility(visible :bool):
	.set_visibility(visible)
	
	mesh_instance.visible = visible
	non_visible_tile.visible = not visible
