extends CenterContainer

const item_scene = preload("res://menus/lobby/player_position/item/item.tscn")


const ANCHORS = [
	[0.5, 0.0, 0.5, 0.0], # top
	[0.5, 1.0, 0.5, 1.0], # bottom
	[0.0, 0.5, 0.0, 0.5], # left
	[1.0, 0.5, 1.0, 0.5], # right
	[0.5, 0.5, 0.5, 0.5], # center
]

const MARGINS = [
	[-0.5, 0.0, 0.5, 1.0],  # top (x * width, y * height)
	[-0.5, -1.0, 0.5, 0.0], # bottom
	[0.0, -0.5, 1.0, 0.5],  # left
	[-1.0, -0.5, 0.0, 0.5], # right
	[-0.5, -0.5, 0.5, 0.5], # center
]

var players :Array # PlayerData

onready var holder = $holder

func show_positions():
	for i in holder.get_children():
		holder.remove_child(i)
		i.queue_free()
		
	var player_positions = {}
		
	for i in players:
		var p :PlayerData = i
		player_positions[p.spawn_position] = p
		
	for i in player_positions.keys():
		var item = item_scene.instance()
		var p :PlayerData = player_positions[i]
		item.team = p.team
		item.color = EntityIndex.player_colors[p.color_idx]
		holder.add_child(item)
		apply_layout(item, i, Vector2(45, 45))

func apply_layout(ctrl: Control, i: int, size: Vector2) -> void:
	var a = ANCHORS[i]
	var m = MARGINS[i]

	ctrl.anchor_left = a[0]
	ctrl.anchor_top = a[1]
	ctrl.anchor_right = a[2]
	ctrl.anchor_bottom = a[3]

	ctrl.margin_left = m[0] * size.x
	ctrl.margin_top = m[1] * size.y
	ctrl.margin_right = m[2] * size.x
	ctrl.margin_bottom = m[3] * size.y
		
		
