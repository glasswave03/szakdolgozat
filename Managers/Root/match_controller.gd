## Root of the match being played
##
## Holds the [member MapController] and [member MapScene] instance
class_name MatchController extends Node

var maps: Dictionary[String, PackedScene] = {
	"test_map": preload("res://Features/Worlds/map1.tscn"),
	"small_map": preload("res://Features/Worlds/map2.tscn"),
	
}

@export var map_controller: MapController
@export var map: MapScene


func _ready() -> void:
	#TODO: should be set up through the lobby menu
	
	map_controller = MapController.new()
	add_child(map_controller)
	var selected_map_scene: PackedScene = maps.get("test_map")
	set_map_scene(selected_map_scene)
	map_controller.setup(map)


func set_map_scene(_map_scene: PackedScene) -> void:
	map = _map_scene.instantiate()
