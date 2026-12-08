class_name ComputerPlayerController extends Node

const BARRACKS_SCENE: PackedScene = preload("res://Features/Objects/Buildings/barracks_building.tscn")

const STRATEGY_INTERVAL: float = 1.0
const WARRIOR_TARGET: int = 5
const ARCHER_TARGET: int = 2

var player: Player
var map_controller: MapController
var home_position: Vector2
var elapsed: float = 0.0
var strategy_running: bool = false
var queued_warriors: int = 0
var queued_archers: int = 0


func setup(_player: Player, _map_controller: MapController) -> void:
	player = _player
	map_controller = _map_controller
	var player_index := PlayerManager.players.find(player)
	if player_index >= 0 and player_index < map_controller.map.spawn_points.size():
		home_position = map_controller.map.spawn_points[player_index]


func _process(delta: float) -> void:
	if strategy_running:
		return

	elapsed += delta
	if elapsed >= STRATEGY_INTERVAL:
		elapsed = 0.0
		run_strategy()


func run_strategy() -> void:
	strategy_running = true
	assign_workers_to_gold()

	var barracks := get_owned_barracks()
	if barracks.is_empty():
		await build_barracks()
		barracks = get_owned_barracks()

	if not barracks.is_empty():
		queue_army(barracks.front())
		if is_army_ready():
			attack_enemy()

	strategy_running = false


func assign_workers_to_gold() -> void:
	for object: Node in map_controller.map.get_children():
		if not object is PeasantUnit:
			continue

		var peasant := object as PeasantUnit
		if peasant.owner_player != player:
			continue
		if is_instance_valid(peasant.target):
			if not peasant.target is GoldMine:
				continue
			var target_mine := peasant.target as GoldMine
			if not target_mine.is_depleted:
				continue

		if peasant.current_gold > 0:
			var town_hall := get_nearest_town_hall(peasant.global_position)
			if town_hall != null:
				peasant.target = town_hall
				continue

		peasant.target = get_nearest_gold_mine(peasant.global_position)


func build_barracks() -> void:
	var town_hall := get_nearest_town_hall(home_position)
	if town_hall == null:
		return

	var barracks_template := BARRACKS_SCENE.instantiate() as BarracksBuilding
	if player.gold < barracks_template.gold_cost:
		barracks_template.free()
		return
	barracks_template.free()

	var tilemap := map_controller.tilemap
	var anchor_cell := tilemap.local_to_map(tilemap.to_local(town_hall.global_position))
	for radius in range(2, 7):
		for y in range(-radius, radius + 1):
			for x in range(-radius, radius + 1):
				if maxi(absi(x), absi(y)) != radius:
					continue

				var cell := anchor_cell + Vector2i(x, y)
				var building := await map_controller.placement.place_building_for_player(
					BARRACKS_SCENE,
					player,
					cell
				)
				if building != null:
					return


func queue_army(barracks: BarracksBuilding) -> void:
	if not barracks.has_unit_factory():
		return

	var factory := barracks.unit_factory
	while queued_warriors < WARRIOR_TARGET and factory.spawn_queue.size() < BaseUnitFactory.QUEUE_LIMIT:
		if not factory.queue_unit("Warrior"):
			break
		queued_warriors += 1

	while queued_archers < ARCHER_TARGET and factory.spawn_queue.size() < BaseUnitFactory.QUEUE_LIMIT:
		if not factory.queue_unit("Archer"):
			break
		queued_archers += 1


func is_army_ready() -> bool:
	var warriors := 0
	var archers := 0
	for object: Node in map_controller.map.get_children():
		if not object is BaseUnit:
			continue
		var unit := object as BaseUnit
		if unit.owner_player != player:
			continue
		if unit is WarriorUnit:
			warriors += 1
		elif unit is ArcherUnit:
			archers += 1

	return warriors >= WARRIOR_TARGET and archers >= ARCHER_TARGET


func attack_enemy() -> void:
	var target := get_nearest_enemy_unit()
	if target == null:
		target = get_enemy_base()
	if target == null:
		return

	for object: Node in map_controller.map.get_children():
		if not object is BaseUnit:
			continue
		var unit := object as BaseUnit
		if unit.owner_player == player and (unit is WarriorUnit or unit is ArcherUnit):
			unit.target = target


func get_owned_barracks() -> Array[BarracksBuilding]:
	var result: Array[BarracksBuilding] = []
	for object: Node in map_controller.map.get_children():
		if not object is BarracksBuilding:
			continue
		var barracks := object as BarracksBuilding
		if barracks.owner_player == player:
			result.append(barracks)
	return result


func get_nearest_town_hall(position: Vector2) -> TownHallBuilding:
	var closest: TownHallBuilding
	var closest_distance: float = INF
	for object: Node in map_controller.map.get_children():
		if not object is TownHallBuilding:
			continue
		var town_hall := object as TownHallBuilding
		if town_hall.owner_player != player:
			continue
		var distance := position.distance_squared_to(town_hall.global_position)
		if distance < closest_distance:
			closest = town_hall
			closest_distance = distance
	return closest
func get_nearest_gold_mine(position: Vector2) -> GoldMine:
	var closest: GoldMine
	var closest_distance: float = INF
	for object: Node in map_controller.map.mines.get_children():
		if not object is GoldMine:
			continue
		var mine := object as GoldMine
		if mine.is_depleted:
			continue
		var distance := position.distance_squared_to(mine.global_position)
		if distance < closest_distance:
			closest = mine
			closest_distance = distance
	return closest


func get_nearest_enemy_unit() -> BaseUnit:
	var closest: BaseUnit
	var closest_distance: float = INF
	for object: Node in map_controller.map.get_children():
		if not object is BaseUnit:
			continue
		var unit := object as BaseUnit
		if unit.owner_player == null or unit.owner_player == player:
			continue
		var distance := home_position.distance_squared_to(unit.global_position)
		if distance < closest_distance:
			closest = unit
			closest_distance = distance
	return closest


func get_enemy_base() -> BaseBuilding:
	var closest: BaseBuilding
	var closest_distance: float = INF
	for object: Node in map_controller.map.get_children():
		if not object is BaseBuilding:
			continue
		var building := object as BaseBuilding
		if building.owner_player == null or building.owner_player == player:
			continue

		if building is TownHallBuilding:
			return building

		var distance := home_position.distance_squared_to(building.global_position)
		if distance < closest_distance:
			closest = building
			closest_distance = distance
	return closest
