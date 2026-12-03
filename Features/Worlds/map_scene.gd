## Holds the settings, tilemap and camera of the map scene.
##
## Base class of all maps that can be created. Through the MapSettings
## Resource, you can add more data to the map.
## To make a new map, a new script extending MapScene needs to be created
## and configured through there. A TileMapLayer and a Camera2D must be added.
class_name MapScene extends Node2D

@export var settings: Resource
@export var tilemap: TileMapLayer
@export var camera: Camera2D
@export var spawn_points: Array[Vector2]

@onready var spawns: Node2D = $Spawns
@onready var mines: Node2D = $Mines


func setup_spawn_points() -> void:
	for child in spawns.get_children():
		if child is Marker2D:
			spawn_points.append(child.global_position)


func setup_objects() -> void:
	var map_controller := Global.game_manager.match_controller.map_controller
	var targeted_func: Callable = map_controller.interactions._on_object_targeted
	var all_mines: Array = mines.get_children()
	if all_mines.size() <= 0:
		return
	
	for child: GoldMine in all_mines:
		child.targeted.connect(targeted_func)
