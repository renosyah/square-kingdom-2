extends Control

const dragable_card_scene = preload("res://assets/user_interface/dragable_card/dragable_card.tscn")

var dragable_item

onready var squad_current = $HBoxContainer/SafeArea/squad_current
onready var squad_campaign_pool = $HBoxContainer/squad_campaign_pool

onready var squad_current_highlight = $HBoxContainer/SafeArea/squad_current/highlight
onready var squad_campaign_pool_highlight =  $HBoxContainer/squad_campaign_pool/highlight

onready var current_squad_holder = $HBoxContainer/SafeArea/squad_current/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/MarginContainer/squad_holder
onready var squad_campaign_pools_holder =  $HBoxContainer/squad_campaign_pool/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/MarginContainer/squad_holder

onready var areas = {
	squad_current:squad_current_highlight,
	squad_campaign_pool:squad_campaign_pool_highlight
}

const required_squad = [0,1,2,3,4,5,6,7,8] # basic squad
onready var squad_current_datas :Array
onready var squad_campaign_pools_datas :Array = GlobalCampaign.current_campaign.current_squads
func _ready():
	prepare_datas()
	display_current_squad()
	display_current_squad_campaign_pool()
	
func _process(delta):
	var pos = dragable_item.rect_position
	for key in areas.keys():
		areas[key].visible = _is_point_inside_area(key, pos)
		
func prepare_datas():
	squad_current_datas.clear()
	
	for i in Global.current_squads:
		var s = SquadData.new()
		s.from_dictionary(i.to_dictionary().duplicate())
		squad_current_datas.append(s)
		
	# you cant remove and iterate index at same loop
	# smart way is just take item at 0 and remove 0
	for _i in required_squad.size():
		squad_campaign_pools_datas.append(squad_current_datas[0])
		squad_current_datas.remove(0)

func display_current_squad():
	for i in current_squad_holder.get_children():
		current_squad_holder.remove_child(i)
		i.queue_free()
		
	var idx = 0
	for data in squad_current_datas:
		var card = preload("res://assets/user_interface/squad_card/squad_card.tscn").instance()
		data.color_idx = Global.player_data.color_idx
		card.data = data
		
		var dragable = dragable_card_scene.instance()
		var c = MarginContainer.new()
		c.mouse_filter = MOUSE_FILTER_IGNORE
		c.add_child(card)
		
		dragable.connect("on_grab", self, "_on_card_on_grab", [c, squad_current_datas[idx]])
		dragable.connect("on_draging", self, "_on_card_on_draging", [idx, 1])
		dragable.connect("on_release", self, "_on_card_on_release", [idx, 1])
		dragable.connect("on_cancel", self, "_on_card_on_cancel")
		
		current_squad_holder.add_child(dragable)
		dragable.add_child(c)
		
		idx += 1
		
func display_current_squad_campaign_pool():
	for i in squad_campaign_pools_holder.get_children():
		squad_campaign_pools_holder.remove_child(i)
		i.queue_free()
		
	var idx = 0
	for data in squad_campaign_pools_datas:
		var card = preload("res://assets/user_interface/squad_card/squad_card.tscn").instance()
		data.color_idx = Global.player_data.color_idx
		card.data = data
		
		var dragable = dragable_card_scene.instance()
		var c = MarginContainer.new()
		c.mouse_filter = MOUSE_FILTER_IGNORE
		c.add_child(card)
		
		dragable.connect("on_grab", self, "_on_card_on_grab", [c, squad_campaign_pools_datas[idx]])
		dragable.connect("on_draging", self, "_on_card_on_draging", [idx, 2])
		dragable.connect("on_release", self, "_on_card_on_release", [idx, 2])
		dragable.connect("on_cancel", self, "_on_card_on_cancel")
		
		squad_campaign_pools_holder.add_child(dragable)
		dragable.add_child(c)
		
		idx += 1
		
func _is_point_inside_area(container :MarginContainer, point: Vector2) -> bool:
	var x: bool = point.x >= container.rect_global_position.x and point.x <= container.rect_global_position.x + (container.rect_size.x * container.get_global_transform_with_canvas().get_scale().x)
	var y: bool = point.y >= container.rect_global_position.y and point.y <= container.rect_global_position.y + (container.rect_size.y * container.get_global_transform_with_canvas().get_scale().y)
	return x and y
	
func _on_card_on_grab(card, pos, container, data):
	card.modulate.a = 0.2
	dragable_item.visible = true
	dragable_item.rect_position = pos
	dragable_item.add_child(container.duplicate(true))
	set_process(true)
	
func _on_card_on_draging(card, pos, idx, type_drag):
	dragable_item.rect_position = pos
	
func _on_card_on_release(card, pos, idx, type_drag):
	card.modulate.a = 1
	dragable_item.visible = false
	var _child = dragable_item.get_child(0)
	dragable_item.remove_child(_child)
	_child.queue_free()
	set_process(false)
	
	# asume drag from squad to squad campaign pool
	if type_drag == 1 and areas[squad_campaign_pool].visible:
		squad_campaign_pools_datas.append(squad_current_datas[idx])
		squad_current_datas.remove(idx)
		
	# asume drag from squad campaign pool to squad
	if type_drag == 2 and areas[squad_current].visible and not idx in required_squad:
		squad_current_datas.append(squad_campaign_pools_datas[idx])
		squad_campaign_pools_datas.remove(idx)
		
	display_current_squad()
	display_current_squad_campaign_pool()
	
	for key in areas.keys():
		areas[key].visible = false
		
func _on_card_on_cancel(card):
	card.modulate.a = 1
	dragable_item.visible = false
	var _child = dragable_item.get_child(0)
	dragable_item.remove_child(_child)
	_child.queue_free()
	set_process(false)
	
	for key in areas.keys():
		areas[key].visible = false
		
func _on_import_all_pressed():
	var size :int = squad_current_datas.size()
	for _i in size:
		squad_campaign_pools_datas.append(squad_current_datas[0])
		squad_current_datas.remove(0)
		
	display_current_squad()
	display_current_squad_campaign_pool()
