extends MarginContainer

const item_scene = preload("res://menus/gameplay/ui/objective_panel/item/item.tscn")

var player_ids :Dictionary
var objectives :Dictionary

onready var holder = $MarginContainer/VBoxContainer/holder

func update_progress(player_id :String, v :int):
	if not objectives.has(player_id):
		return
		
	var prev_item = get_node_or_null(
		NodePath("%s/%s" % [holder.get_path(), player_id])
	)
	if prev_item == null:
		return
		
	var objs = objectives[player_id]
	objs[0] += v
	
	prev_item.update_progress(objs[0], objs[1])
		
func update_ui():
	for i in holder.get_children():
		holder.remove_child(i)
		i.queue_free()
		
	for id in objectives.keys():
		var v = objectives[id]
		var item = item_scene.instance()
		item.player = player_ids[id]
		item.name = id
		holder.add_child(item)
		item.update_progress(v[0], v[1])
