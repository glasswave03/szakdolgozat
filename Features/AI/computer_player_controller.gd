class_name ComputerPlayerController extends Node

const BARRACKS_SCENE: PackedScene = preload("res://Features/Objects/Buildings/barracks_building.tscn")
const HOUSE_SCENE: PackedScene = preload("res://Features/Objects/Buildings/house_building.tscn")

const STRATEGY_INTERVAL: float = 1.0
const WARRIOR_TARGET: int = 5
const ARCHER_TARGET: int = 2
const PEASANT_TARGET: int = 5

var player: Player
var map_controller: MapController
var home_position: Vector2
var elapsed: float = 0.0
var strategy_running: bool = false
var army_launched: bool = false
var ready_units: Array[BaseUnit] = []
var deployed_units: Array[BaseUnit] = []
var peasants: Array[PeasantUnit] = []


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
		var barracks_building: BarracksBuilding = barracks.front()
		if not barracks_building.unit_factory.unit_spawned.is_connected(_on_unit_spawned):
			barracks_building.unit_factory.unit_spawned.connect(_on_unit_spawned)
		await ensure_population_capacity(barracks_building)
		queue_army(barracks_building)
		if dispatch_wave():
			await ensure_population_capacity(barracks_building)
			queue_army(barracks_building)

	if army_launched:
		attack_enemy()

	strategy_running = false


func queue_peasant() -> void:
	var town_hall := get_nearest_town_hall(home_position)
	var peasant_template := PeasantUnit.create_unit()
	var peasant_cost := peasant_template.gold_cost
	
	while not has_enough_peasants() and player.gold >= peasant_cost:
		town_hall.unit_factory.queue_unit("Peasant")


func has_enough_peasants() -> bool:
	peasants.clear()
	
	for object: Node in map_controller.map.get_children():
		if not object is PeasantUnit:
			continue
		var peasant := object as PeasantUnit
		
		if peasant.owner_player == player:
			peasants.append(peasant)
	
	if peasants.size() >= PEASANT_TARGET:
		return true
	
	return false


func assign_workers_to_gold() -> void:
	for object: Node in map_controller.map.get_children():
		if not object is PeasantUnit:
			continue

		var peasant := object as PeasantUnit
		if peasant.owner_player != player:
			continue
		
		if not has_enough_peasants():
			queue_peasant()
		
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

	await build_structure(BARRACKS_SCENE, town_hall)


func ensure_population_capacity(barracks: BarracksBuilding) -> void:
	if not barracks.has_unit_factory():
		return

	prune_unit_groups()
	var ready_warriors := count_units_of_type(ready_units).x
	var ready_archers := count_units_of_type(ready_units).y
	var queued_warriors := 0
	var queued_archers := 0
	var queued_population := 0
	
	for queued_unit: BaseUnit in barracks.unit_factory.spawn_queue:
		queued_population += queued_unit.population
		if queued_unit is WarriorUnit:
			queued_warriors += 1
		elif queued_unit is ArcherUnit:
			queued_archers += 1

	var warrior_template := WarriorUnit.create_unit()
	var archer_template := ArcherUnit.create_unit()
	var warrior_population := warrior_template.population
	var archer_population := archer_template.population
	warrior_template.free()
	archer_template.free()
	var remaining_population := (
		maxi(0, WARRIOR_TARGET - ready_warriors - queued_warriors) * warrior_population
		+ maxi(0, ARCHER_TARGET - ready_archers - queued_archers) * archer_population
	)
	var town_hall := get_nearest_town_hall(home_position)
	while (
		player.population + queued_population + remaining_population > player.max_population
	):
		if town_hall == null or player.gold < get_building_cost(HOUSE_SCENE):
			return
		var house := await build_structure(HOUSE_SCENE, town_hall)
		if house == null:
			return


func get_building_cost(scene: PackedScene) -> int:
	var building := scene.instantiate() as BaseBuilding
	var cost := building.gold_cost
	building.free()
	return cost


func build_structure(scene: PackedScene, town_hall: TownHallBuilding) -> BaseBuilding:
	if player.gold < get_building_cost(scene):
		return null
	
	var tilemap := map_controller.tilemap
	var anchor_cell := tilemap.local_to_map(tilemap.to_local(town_hall.global_position))
	
	for radius in range(2, 7):
		for y in range(-radius, radius + 1):
			for x in range(-radius, radius + 1):
				if maxi(absi(x), absi(y)) != radius:
					continue
				
				var cell := anchor_cell + Vector2i(x, y)
				var building := await map_controller.placement.place_building_for_player(
					scene,
					player,
					cell
				)
				if building != null:
					return building
	
	return null


func queue_army(barracks: BarracksBuilding) -> void:
	prune_unit_groups()
	var warrior_count := count_units_of_type(ready_units).x
	var archer_count := count_units_of_type(ready_units).y
	var factory := barracks.unit_factory
	for queued_unit: BaseUnit in factory.spawn_queue:
		if queued_unit is WarriorUnit:
			warrior_count += 1
		elif queued_unit is ArcherUnit:
			archer_count += 1

	while warrior_count < WARRIOR_TARGET and factory.spawn_queue.size() < BaseUnitFactory.QUEUE_LIMIT:
		if not factory.queue_unit("Warrior"):
			break
		warrior_count += 1

	while archer_count < ARCHER_TARGET and factory.spawn_queue.size() < BaseUnitFactory.QUEUE_LIMIT:
		if not factory.queue_unit("Archer"):
			break
		archer_count += 1


func is_wave_ready() -> bool:
	return count_units_of_type(ready_units).x >= WARRIOR_TARGET \
		and count_units_of_type(ready_units).y >= ARCHER_TARGET


func dispatch_wave() -> bool:
	if not is_wave_ready():
		return false
	
	prune_unit_groups()
	for unit: BaseUnit in ready_units:
		deployed_units.append(unit)
	ready_units.clear()
	if not deployed_units.is_empty():
		army_launched = true
	return true


func _on_unit_spawned(unit: BaseUnit, _rally_pos: Vector2) -> void:
	if unit.owner_player == player and not ready_units.has(unit):
		ready_units.append(unit)


func prune_unit_groups() -> void:
	var i: int = 0
	while i < ready_units.size() - 1:
		var unit := ready_units[i]
		if not is_instance_valid(unit):
			ready_units.remove_at(i)
		i += 1
	
	i = 0
	while i < deployed_units.size() - 1:
		var unit := deployed_units[i]
		if not is_instance_valid(unit):
			deployed_units.remove_at(i)
		i += 1


func count_units_of_type(units_to_count: Array[BaseUnit]) -> Vector2i:
	var warrior_count := 0
	var archer_count := 0
	for unit: BaseUnit in units_to_count:
		if is_instance_valid(unit):
			if unit is WarriorUnit:
				warrior_count += 1
			elif unit is ArcherUnit:
				archer_count += 1
	return Vector2(warrior_count, archer_count)


func attack_enemy() -> void:
	prune_unit_groups()
	var target: BaseObject = get_nearest_enemy_unit(true)
	if target == null:
		target = get_enemy_base(true)
	if target == null:
		target = get_nearest_enemy_unit()
	if target == null:
		target = get_enemy_base()

	for unit: BaseUnit in deployed_units:
		if is_instance_valid(target) and is_instance_valid(unit):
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


func get_nearest_enemy_unit(ai_only: bool = false) -> BaseUnit:
	var closest: BaseUnit
	var closest_distance: float = INF

	for object: Node in map_controller.map.get_children():
		if not object is BaseUnit:
			continue
		
		var unit := object as BaseUnit

		if unit.owner_player == null or unit.owner_player == player:
			continue
		if ai_only and not unit.owner_player.is_ai:
			continue
		
		var distance := home_position.distance_squared_to(unit.global_position)

		if distance < closest_distance:
			closest = unit
			closest_distance = distance
	
	return closest


func get_enemy_base(ai_only: bool = false) -> BaseBuilding:
	var closest: BaseBuilding
	var closest_distance: float = INF

	for object: Node in map_controller.map.get_children():
		if not object is BaseBuilding:
			continue
		
		var building := object as BaseBuilding

		if building.owner_player == null or building.owner_player == player:
			continue
		if ai_only and not building.owner_player.is_ai:
			continue

		var distance := home_position.distance_squared_to(building.global_position)

		if distance < closest_distance:
			closest = building
			closest_distance = distance
			if building is TownHallBuilding:
				return building
	
	return closest
