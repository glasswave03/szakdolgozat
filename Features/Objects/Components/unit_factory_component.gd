class_name BaseUnitFactory extends Node2D

signal unit_spawned(unit: BaseUnit, rally_pos: Vector2)

const QUEUE_LIMIT: int = 5


@onready var timer: Timer = $SpawnTimer
@onready var spawn_bar: ProgressBar = $SpawnBar
@onready var building: BaseBuilding = get_parent()
@onready var rally_point: Sprite2D = $RallyPoint

var spawn_time: float
var spawn_offset: Vector2 = Vector2(-10, 70)
var spawn_queue: Array[BaseUnit] = []
var time_queue: Array[float] = []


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
		printerr("Unknown unit type: ", type)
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
		unit.queue_free()
		return false

	if player.gold < unit.gold_cost:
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
	print("remaining: ", spawn_queue)
	
	if not spawn_queue.is_empty():
		start_timer()


func make_unit() -> void:
	var unit: BaseUnit = spawn_queue.pop_front()
	var map_controller := Global.game_manager.match_controller.map_controller
	var building_owner := building.owner_player
	
	building.add_sibling(unit)
	unit.global_position += building.global_position + spawn_offset
	unit.setup(Vector2i(unit.global_position), map_controller, building_owner)
	
	unit_spawned.emit(unit, rally_point.global_position)


func start_timer() -> void:
	spawn_time = spawn_queue.front().spawn_time
	timer.start(spawn_time)


func set_rally_point(pos: Vector2) -> void:
	rally_point.global_position = pos
