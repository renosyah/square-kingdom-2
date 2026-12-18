extends Spatial

const nav = preload("res://assets/tile_highlight/allow_nav_material.tres")
const no_nav = preload("res://assets/tile_highlight/blocked_nav_material.tres")

var data :NavigationData

onready var mesh_instance = $MeshInstance
onready var label_3d = $Label3D

func enable(v :bool):
	mesh_instance.set_surface_material(0, nav if v else no_nav)
	label_3d.text = "%s\n%s (%s)" % [data.id, data.navigation_id, data.weight]
