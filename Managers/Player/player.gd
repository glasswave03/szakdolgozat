## A player in the match currently being played
class_name Player extends RefCounted

signal lost(player: Player)

var display_name: String
var team: PlayerManager.Teams
var is_ai: bool = false
var buildings: int = 0
var units: int = 0
var gold: int = 0
var population: int = 0
var max_population: int = 10


func get_stats_string() -> String:
	return "Team " + str(team) + ": " + display_name + " has: " + str(buildings) + " buildings, " + \
	str(units) + " units, " + str(population) + "/" + str(max_population) + ", " + str(gold) + " gold."


func get_color() -> Color:
	match team:
		1:
			return Color.BLUE
		2:
			return Color.DARK_RED
		3:
			return Color.DARK_GREEN
		4:
			return Color.YELLOW
		_:
			return Color.GRAY


func lose() -> void:
	if units == 0 and buildings == 0:
		lost.emit(self)


func can_afford(thing: BaseObject) -> bool:
	if thing.gold_cost <= gold:
		return true
	
	var msg := " cannot afford " + thing.name + ". Need " + str(thing.gold_cost - gold)
	
	Global.game_manager.debug_ui.show_error(self, msg)
	
	printerr(self.display_name, msg)
	return false


func pay_for(thing: BaseObject) -> void:
	gold -= thing.gold_cost
	print("current gold: ", gold)
