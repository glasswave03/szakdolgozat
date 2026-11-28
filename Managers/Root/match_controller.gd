## Root of the match being played
##
## Holds the [member MapController] and [member MapScene] instance
class_name MatchController extends Node

var map_controller: MapController
var selected_map_scene: Dictionary[String, PackedScene] = {
	"test_map": preload("res://Features/Worlds/map1.tscn"),
	"small_map": preload("res://Features/Worlds/map2.tscn"),
	
}


func _ready() -> void:
	PlayerManager.one_player_remaining.connect(match_finished)


func setup_match(players: Array[Player]) -> bool:
	map_controller = MapController.new()
	add_child(map_controller)
	
	var map_scene: PackedScene = selected_map_scene.get("small_map")
	map_controller.setup(map_scene)

	var map := map_controller.map
	#PlayerManager.add_players(players)
	
	if players.size() <= 1 or players.size() > map.settings.max_players:
		call_deferred("queue_free")
		return false
	
	for i in players.size():
		players[i].team = i+1 as PlayerManager.Teams
		players[i].gold = map.settings.starting_gold
		
		map_controller.spawn_starting_peasants(players[i], i)
		
	
	return true


func match_finished() -> void:
	#TODO: victory screen
	Global.game_manager.end_match()
