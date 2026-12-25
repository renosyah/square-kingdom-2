extends Control

signal save
signal close

const dragable_card_scene = preload("res://assets/user_interface/dragable_card/dragable_card.tscn")

export var squads :Array
export var armies :Array
export var veterancies :Array

export var save_on_back :bool
export var show_squad_panel :bool = true

onready var title_army = $Control/VBoxContainer/HBoxContainer/VBoxContainer/army_container/VBoxContainer/HBoxContainer2/title_army

onready var squad_holder =  $Control/VBoxContainer/HBoxContainer/squad_container/VBoxContainer/MarginContainer/ScrollContainer/VBoxContainer/MarginContainer/squad_holder
onready var army_squad_holder = $Control/VBoxContainer/HBoxContainer/VBoxContainer/army_container/VBoxContainer/HBoxContainer/army_squad_holder_holder

onready var army_container = $Control/VBoxContainer/HBoxContainer/VBoxContainer/army_container
onready var squad_container = $Control/VBoxContainer/HBoxContainer/squad_container
onready var trash_area = $Control/VBoxContainer/HBoxContainer/VBoxContainer/HBoxContainer/trash_area

onready var trash_highlight = $Control/VBoxContainer/HBoxContainer/VBoxContainer/HBoxContainer/trash_area/highlight
onready var army_highlight =  $Control/VBoxContainer/HBoxContainer/VBoxContainer/army_container/highlight
onready var squad_highlight = $Control/VBoxContainer/HBoxContainer/squad_container/highlight

onready var dragable_item = $dragable_item
onready var rng_army = $Control/VBoxContainer/HBoxContainer/VBoxContainer/army_container/VBoxContainer/HBoxContainer2/rng_army

onready var info = $Control/VBoxContainer/HBoxContainer/VBoxContainer/HBoxContainer/info
onready var snack_bar = $snack_bar
onready var confirm_popup = $confirm_popup
onready var save_button = $Control/VBoxContainer/MarginContainer/HBoxContainer/save
onready var popup_display_army_card = $popup_display_army_card

onready var change_vets = $Control/VBoxContainer/HBoxContainer/squad_container/VBoxContainer/HBoxContainer/change_vets
onready var squad_title = $Control/VBoxContainer/HBoxContainer/squad_container/VBoxContainer/HBoxContainer/squad_title

onready var areas = {
	trash_area:trash_highlight,
	army_container:army_highlight,
	squad_container:squad_highlight
}

var index_target :int # for re arrage army
var target_holder
var temp_current_army :Array = []
var temp_current_veterancy :Array

var current_veterancy_level :int = 0


func _ready():
	save_button.visible = not save_on_back
	squad_container.visible = show_squad_panel
	rng_army.visible = show_squad_panel
	popup_display_army_card.visible = false

func display():
	temp_current_army = armies.duplicate()
	temp_current_veterancy = veterancies.duplicate()
	
	display_current_squad()
	display_current_army()
	
	var dup = SquadData.new()
	dup.from_dictionary(squads[0].to_dictionary())
	dup.color_idx = Global.player_data.color_idx
	dup.veterancy_level = current_veterancy_level
	
	dup.extra = {}
	dup.append_extra(Global.get_total_cards_extra_bonuses(Global.current_army_cards).get_extra())
	dup.append_extra(EntityIndex.personal_equipments[dup.personal_equipment_idx][3])
	dup.append_extra(EntityIndex.perks[dup.perk_idx][3])
	dup.append_extra(EntityIndex.banner_bonus[dup.banner_icon_idx])
	
	info.display_info(dup)
	
func _process(delta):
	var pos = dragable_item.rect_position
	for key in areas.keys():
		areas[key].visible = _is_point_inside_area(key, pos)
		
func display_current_squad():
	for i in squad_holder.get_children():
		squad_holder.remove_child(i)
		i.queue_free()
		
	var idx = 0
	for data in squads:
		var dup = data.duplicate()
		dup.color_idx = Global.player_data.color_idx
		dup.veterancy_level = current_veterancy_level
		
		var card = preload("res://assets/user_interface/squad_card/squad_card.tscn").instance()
		card.data = dup
		
		var dragable = dragable_card_scene.instance()
		var c = MarginContainer.new()
		c.mouse_filter = MOUSE_FILTER_IGNORE
		c.add_child(card)
		
		dragable.connect("on_grab", self, "_on_card_on_grab", [c, squads[idx]])
		dragable.connect("on_draging", self, "_on_card_on_draging", [idx, 1])
		dragable.connect("on_release", self, "_on_card_on_release", [idx, 1])
		dragable.connect("on_cancel", self, "_on_card_on_cancel")
		
		squad_holder.add_child(dragable)
		dragable.add_child(c)
		
		idx += 1
	
func display_current_army():
	for i in army_squad_holder.get_children():
		army_squad_holder.remove_child(i)
		i.queue_free()
		
	var idx = 0
	for i in temp_current_army:
		var dup = squads[i].duplicate()
		dup.color_idx = Global.player_data.color_idx
		dup.veterancy_level = temp_current_veterancy[idx]
		
		var card = preload("res://assets/user_interface/squad_card/squad_card.tscn").instance()
		card.data = dup
		
		var dragable = dragable_card_scene.instance()
		var c = MarginContainer.new()
		c.mouse_filter = MOUSE_FILTER_IGNORE
		c.add_child(card)
		
		dragable.connect("on_grab", self, "_on_card_on_grab", [c, squads[i]])
		dragable.connect("on_draging", self, "_on_card_on_draging", [idx,2])
		dragable.connect("on_release", self, "_on_card_on_release", [idx, 2])
		dragable.connect("on_cancel", self, "_on_card_on_cancel")
		
		army_squad_holder.add_child(dragable)
		dragable.name = "army_squad_card_%s" % idx
		dragable.add_child(c)
		
		idx += 1
	
	var value = Global.get_army_value(temp_current_army, temp_current_veterancy)
	title_army.text = "  Army Value %s (%s/%s)" % [value, temp_current_army.size(), Global.max_army_size]
	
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
	
	var dup = SquadData.new()
	dup.from_dictionary(data.to_dictionary())
	dup.color_idx = Global.player_data.color_idx
	dup.veterancy_level = current_veterancy_level
	
	dup.extra = {}
	dup.append_extra(Global.get_total_cards_extra_bonuses(Global.current_army_cards).get_extra())
	dup.append_extra(EntityIndex.personal_equipments[dup.personal_equipment_idx][3])
	dup.append_extra(EntityIndex.perks[dup.perk_idx][3])
	dup.append_extra(EntityIndex.banner_bonus[dup.banner_icon_idx])
	
	info.display_info(dup)
	
	target_holder = null
	
func _on_card_on_draging(card, pos, idx, type_drag):
	dragable_item.rect_position = pos
	
	if army_squad_holder.get_child_count() == 0:
		return
		
	if type_drag == 2:
		var crd = _get_closes_child(army_squad_holder, pos)
		index_target = army_squad_holder.get_children().find(crd)
		
		if target_holder:
			target_holder.modulate.a = 1
				
		if crd != card:
			crd.modulate.a = 0.6
			target_holder = crd
	
func _on_card_on_release(card, pos, idx, type_drag):
	card.modulate.a = 1
	dragable_item.visible = false
	var _child = dragable_item.get_child(0)
	dragable_item.remove_child(_child)
	_child.queue_free()
	set_process(false)
	
	# asume drag from squad to army container
	if type_drag == 1 and areas[army_container].visible:
		if temp_current_army.size() < Global.max_army_size:
			temp_current_army.append(idx)
			var last_idx = temp_current_army.size() - 1
			temp_current_veterancy[last_idx] = current_veterancy_level
			
	# [UNUSED]
	# asume drag from squad to trash
	# and ajust the army too
	if type_drag == 1 and areas[trash_area].visible:
		confirm_popup.show_popup("Delete","Delete this Squad?")
		confirm_popup.visible = true
		var result = yield(confirm_popup,"confirmed")
		confirm_popup.visible = false
		if result:
			squads.remove(idx)
			display_current_squad()
		
			var dups = temp_current_army.duplicate()
			temp_current_army.clear()
			temp_current_veterancy = Global.default_veterancies.duplicate()
			
			for new_idx in dups:
				if new_idx != idx:
					temp_current_army.append(new_idx)
			
	if type_drag == 2:
		# of nothing, re arange the squad card order? 
		if areas[army_container].visible and index_target != -1 and index_target != idx:
			army_squad_holder.get_child(index_target).modulate.a = 1
			Utils.move_array_item(temp_current_army, idx, index_target)
			Utils.move_array_item(temp_current_veterancy, idx, index_target)
			
		# asume drag from army container to trash or back to squad
		# which honestly work the same as removing it
		if areas[trash_area].visible or (areas[squad_container].visible and show_squad_panel):
			if temp_current_army.size() > 0:
				temp_current_army.remove(idx)
				temp_current_veterancy.remove(idx)
				temp_current_veterancy.append(idx)
			
	display_current_army()
	save_button.disabled = temp_current_army.size() < 4
	
	for key in areas.keys():
		areas[key].visible = false
		

func _get_closes_child(holder, from):
	var list = holder.get_children()
	if list.empty():
		return null
		
	var current = list[0]
	var dist :float = (current.rect_global_position).distance_squared_to(from)
	for i in list:
		if i == current:
			continue
			
		var dist_2 = (i.rect_global_position).distance_squared_to(from)
		if dist_2 < dist:
			current = i
			dist = dist_2
			
	return current
	
func _on_card_on_cancel(card):
	card.modulate.a = 1
	dragable_item.visible = false
	var _child = dragable_item.get_child(0)
	dragable_item.remove_child(_child)
	_child.queue_free()
	set_process(false)
	
	for key in areas.keys():
		areas[key].visible = false
		
func _on_save_pressed():
	snack_bar.text = "Army saved!"
	snack_bar.show()
	
	emit_signal("save", temp_current_army)

func _on_rng_army_pressed():
	temp_current_army.clear()
	temp_current_veterancy = Global.default_veterancies.duplicate()
	
	for i in Global.max_army_size:
		var idx = randi() % squads.size()
		temp_current_army.append(idx)
		temp_current_veterancy[i] = [0,1,2,3].pick_random()
		
	Global.sort_army(temp_current_army)
	display_current_army()
	
func _on_back_pressed():
	if save_on_back:
		if temp_current_army.size() < 4:
			snack_bar.text = "Army require min 4 squad!"
			snack_bar.show()
			return
		
		emit_signal("save", temp_current_army, temp_current_veterancy)
		emit_signal("close")
		return
		
	display()
	emit_signal("close")

func _on_cards_pressed():
	popup_display_army_card.army_cards = Global.current_army_cards
	popup_display_army_card.display()
	popup_display_army_card.visible = true

func _on_popup_display_army_card_close():
	popup_display_army_card.visible = false

func _on_popup_display_army_card_cards_updated():
	pass # Replace with function body.

func _on_clear_army_pressed():
	confirm_popup.show_popup("Clear","Clear Army?")
	confirm_popup.visible = true
	var result = yield(confirm_popup,"confirmed")
	confirm_popup.visible = false
	if result:
		temp_current_army.clear()
		temp_current_veterancy = Global.default_veterancies.duplicate()
		display_current_army()

func _on_change_vets_pressed():
	var veterancy_icons = EntityIndex.veterancy_icons
	current_veterancy_level += 1
	if current_veterancy_level > veterancy_icons.size() - 1:
		current_veterancy_level = 0
	
	change_vets.icon = veterancy_icons[current_veterancy_level]
	if current_veterancy_level == 0:
		change_vets.icon = preload("res://assets/user_interface/icons/uncheck.png")
	
	display_current_squad()
	display_current_army()
	
	var text = EntityIndex.veterancy_labels[current_veterancy_level]
	squad_title.text = "  Squad: %s" % text


