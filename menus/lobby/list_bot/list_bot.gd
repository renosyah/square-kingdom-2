extends MarginContainer

const item = preload("res://menus/lobby/list_bot/item/item.tscn")

signal close
signal selected(player, squads)

var bots :Array

onready var holder = $VBoxContainer/ScrollContainer/MarginContainer/holder

func _ready():
	var idx = 0
	for title in Global.bot_titles.keys():
		_add_bot(idx, title)
		idx += 1
		
	_display()
	
func _add_bot(idx :int, title :int):
	var results = Global.create_bot_player(title)
	bots.insert(idx, results)
	
func _display():
	for i in holder.get_children():
		holder.remove_child(i)
		i.queue_free()
		
	var idx = 0
	for bot in bots:
		var i = item.instance()
		i.player = bot[0]
		i.squads = bot[1]
		i.connect("pressed", self, "_item_pressed", [idx, bot])
		holder.add_child(i)
		idx += 1

func _item_pressed(i, bot):
	var army_size = bot[1].size()
	emit_signal("selected", bot[0], bot[1])
	
	bots.remove(i)
	_add_bot(i, army_size)
	_display()

func _on_close_pressed():
	emit_signal("close")
