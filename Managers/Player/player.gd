## A player in the match currently being played
class_name Player extends RefCounted

signal lost(player: Player)

var display_name: String
var team: PlayerManager.Teams
var buildings: int = 0
var units: int = 0
var gold: int = 0
var population: int = 0
var max_population: int = 20


func get_stats_string() -> String:
	return "Team " + str(team) + ": " + display_name + " has: " + str(buildings) + " buildings, " + \
	str(units) + " units, " + str(gold) + " gold."


func lose() -> void:
	if units == 0 and buildings == 0:
		lost.emit(self)


func can_buy(thing: BaseObject) -> bool:
	if thing in [BaseUnit, BaseBuilding]:
		if thing.gold_cost <= gold:
			return true
	
	return false
