## Root of the match being played
##
## Holds the [member MapController] and [member MapScene] instance
class_name MatchController extends Node

var map_controller: MapController
var map_scenes: Array[PackedScene] = [
	load("res://Features/Worlds/map1.tscn"),
	load("res://Features/Worlds/map2.tscn"),
]


func _ready() -> void:
	PlayerManager.one_player_remaining.connect(match_finished)


func setup_match(players: Array[Player], map_id: int) -> bool:
	if players.size() <= 1:
		return false
	
	map_controller = MapController.new()
	add_child(map_controller)
	
	var map_scene: PackedScene = map_scenes.get(map_id)
	map_controller.setup(map_scene)
	
	var map := map_controller.map
	
	if players.size() > map.settings.max_players:
		map_controller.call_deferred("queue_free")
		return false
	
	for i in players.size():
		players[i].team = i+1 as PlayerManager.Teams
		players[i].gold = map.settings.starting_gold
		
		map_controller.spawn_starting_town_hall(players[i], i)
		map_controller.spawn_starting_peasants(players[i], i)
		
		if players[i].is_ai:
			print(players[i], " is a bot player, added to map controller")
			map_controller.add_computer_player(players[i])
	
	Global.game_manager.current_scene = self
	get_tree().paused = false
	map_controller.camera.global_position = map.spawn_points[0]
	
	return true


func match_finished() -> void:
	Global.game_manager.end_match()
