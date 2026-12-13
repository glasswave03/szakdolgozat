class_name BaseUnitFactory extends Node2D

signal unit_spawned(unit: BaseUnit, rally_pos: Vector2)

const QUEUE_LIMIT: int = 5


@onready var timer: Timer = $SpawnTimer
@onready var spawn_bar: ProgressBar = $SpawnBar
@onready var building: BaseBuilding = get_parent()
@onready var rally_point: Sprite2D = $RallyPoint

var spawn_time: float
var spawn_queue: Array[BaseUnit] = []


func _ready() -> void:
	rally_point.hide()


func _process(_delta: float) -> void:
	spawn_bar.max_value = spawn_time
	spawn_bar.value = timer.time_left
	if not spawn_queue.is_empty() and timer.is_stopped():
		start_timer()
	
	if building.select_mode:
		rally_point.show()
	else:
		rally_point.hide()


func queue_unit(type: String) -> bool:
	
	if spawn_queue.size() >= QUEUE_LIMIT:
		printerr("reached max amount of units in queue!")
		return false
	
	var unit: BaseUnit = get_unit_type(type)
	if unit == null:
		printerr("Unknown unit type: " + type)
		return false
	
	var player := building.owner_player
	if player == null:
		unit.free()
		printerr("Cannot queue a unit for an unowned building")
		return false
	
	var queued_population: int = unit.population
	for queued_unit: BaseUnit in spawn_queue:
		queued_population += queued_unit.population
	
	var has_pop: bool = player.population + queued_population <= player.max_population
	if not has_pop:
		var msg := "Not enough population"
		Global.game_manager.debug_ui.show_error(player, msg)
		unit.queue_free()
		return false
	
	if not player.can_afford(unit):
		unit.queue_free()
		return false
	
	player.pay_for(unit)
	
	spawn_queue.push_back(unit)
	print("queued ", type)
	
	if timer.is_stopped():
		start_timer()
	return true


func get_unit_type(type: String) -> BaseUnit:
	var unit: BaseUnit
	match type:
		"Peasant":
			unit = PeasantUnit.create_unit()
		"Warrior":
			unit = WarriorUnit.create_unit()
		"Archer":
			unit = ArcherUnit.create_unit()
	
	return unit


func _on_spawn_timer_timeout() -> void:
	if spawn_queue.is_empty():
		return
	
	make_unit()
	
	if not spawn_queue.is_empty():
		start_timer()


func make_unit() -> void:
	var unit: BaseUnit = spawn_queue.pop_front()
	var map_controller := Global.game_manager.match_controller.map_controller
	var building_owner := building.owner_player
	var building_cell := map_controller.tilemap.local_to_map(map_controller.tilemap.to_local(building.global_position))
	var spawn_cell := find_closest_walkable_cell(building_cell)
	var global_pos := map_controller.tilemap.to_global(map_controller.tilemap.map_to_local(spawn_cell))
	
	building.add_sibling(unit)
	
	unit.global_position = global_pos
	unit.setup(spawn_cell, map_controller, building_owner)
	
	unit_spawned.emit(unit, rally_point.global_position)


func find_closest_walkable_cell(from_cell: Vector2i) -> Vector2i:
	var closest_cell: Vector2i
	var closest_distance_squared: float = INF
	var map_controller := Global.game_manager.match_controller.map_controller
	
	for cell: Vector2i in map_controller.tilemap.get_used_cells():
		var tile_data := map_controller.tilemap.get_cell_tile_data(cell)
		if tile_data == null or not tile_data.get_custom_data("walkable"):
			continue
		
		var distance_squared := from_cell.distance_squared_to(cell)
		if closest_cell == null or distance_squared < closest_distance_squared:
			closest_cell = cell
			closest_distance_squared = distance_squared
	
	return closest_cell


func start_timer() -> void:
	spawn_time = spawn_queue.front().spawn_time
	timer.start(spawn_time)


func set_rally_point(pos: Vector2) -> void:
	rally_point.global_position = pos
