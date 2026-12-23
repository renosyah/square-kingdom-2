extends MarginContainer

signal pressed

const ai_taunts = [
	"\"Your kingdom ends here!\"",
	"\"Prepare to kneel before your new king!\"",
	"\"I hope you brought enough men. You'll need them.\"",
	"\"This battle is already decided.\"",
	"\"Your soldiers will make fine additions to my army.\"",
	"\"I shall send your crown back in pieces.\"",
	"\"Come then! Let us settle this with steel!\"",
	"\"Your walls won't save you this time!\"",
	"\"My men are eager to meet yours.\"",
	"\"I have seen stronger armies guarding a tavern.\"",
	"\"You have my permission to surrender.\"",
	"\"Let us see if your courage matches your ambition.\"",
	"\"Your lands are beautiful. I shall enjoy owning them.\"",
	"\"I hope your soldiers said their prayers.\"",
	"\"Victory will be mine. The only question is how long you last.\"",
	"\"Bring your finest warriors. I want this to be interesting.\"",
	"\"Your banners will burn before sunset!\"",
	"\"A foolish king and a foolish army. How convenient.\"",
	"\"I shall remember your name. Briefly.\"",
	"\"Today, history will remember my victory and your mistake.\"",
	"\"You should have stayed in your castle.\"",
	"\"I brought an army. You brought a donation.\"",
	"\"Your knights look expensive. What a waste.\"",
	"\"No mercy, no prisoners, no regrets.\"",
	"\"May the better commander win. Though I already know who that is.\""
]

var player :PlayerData
var squads :Array

onready var color = $MarginContainer/color
onready var player_icon = $MarginContainer/HBoxContainer/VBoxContainer/player_icon
onready var player_name = $MarginContainer/HBoxContainer/VBoxContainer/CenterContainer/player_name
onready var squads_holder = $MarginContainer/HBoxContainer/MarginContainer/VBoxContainer2/MarginContainer/squads_holder
onready var taunt = $MarginContainer/HBoxContainer/MarginContainer/VBoxContainer2/MarginContainer2/HBoxContainer/MarginContainer/taunt
onready var button = $MarginContainer/HBoxContainer/MarginContainer/VBoxContainer2/MarginContainer2/HBoxContainer/Button

func _ready():
	player_name.text = player.player_name
	player_icon.texture = EntityIndex.squad_potraits[player.potrait_idx]
	color.color = EntityIndex.player_colors[player.color_idx]
	taunt.text = "%s" % ai_taunts.pick_random()
	button.text = "Value : %s" % Global.get_army_value(squads, Global.default_veterancies)

	for i in squads:
		var data :SquadData = Global.current_squads[i].duplicate()
		data.color_idx = player.color_idx
		var card = preload("res://assets/user_interface/squad_card/squad_card.tscn").instance()
		card.data = data
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		squads_holder.add_child(card)

func _on_Button_pressed():
	emit_signal("pressed")
