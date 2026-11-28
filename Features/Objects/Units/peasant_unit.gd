class_name PeasantUnit extends BaseUnit

signal deposit(gold: int, to: Player)

var assigned_goldmine: GoldMine
var closest_town_hall: TownHallBuilding
var current_gold: int = 0
var max_gold: int = 10


func _ready() -> void:
	super()


func setup(cell_pos: Vector2i, map_controller: MapController, player: Player) -> void:
	super(cell_pos, map_controller, player)
	deposit.connect(map_controller.interactions._on_gold_deposited)
	print(deposit.get_connections())


func target_check() -> void:
	if attack_cooldown > 0.0:
		return
	print("targeted: ", target.name)
	attack_cooldown = combat_resource.attack_rate
	
	if target.team != team and (target is BaseUnit or target is BaseBuilding):
		target.take_damage(attack_damage)
	elif target is GoldMine:
		if target.is_depleted:
			if current_gold > 0:
				target = get_closest_town_hall()
		
		elif current_gold < max_gold:
			var stop_cell: PackedVector2Array = [Vector2(current_cell)]
			set_path(stop_cell)
			print("did something, didnt collect gold yet tho ", target)
			collect_gold()
	elif target.team == team and target is TownHallBuilding:
		deposit_gold()
		if current_gold == 0:
			go_to_goldmine()


func collect_gold() -> void:
	var value: int = 0
	var gold_per_hit: int = int(attack_damage)
	
	assigned_goldmine = target
	
	if assigned_goldmine.gold_amount <= gold_per_hit and assigned_goldmine.gold_amount > 0:
		value = assigned_goldmine.gold_amount
	elif gold_per_hit + current_gold >= max_gold:
		value = (gold_per_hit + current_gold) - max_gold
	else:
		value = gold_per_hit
	
	print(assigned_goldmine.gold_amount, " - ", value, " = ", assigned_goldmine.gold_amount-value, " gold remaining in mine")
	assigned_goldmine.take_damage(value)
	current_gold += value
	if current_gold == max_gold:
		take_gold_to_town_hall()
	print(name, " collected ", value, " gold, holding: ", current_gold, "/", max_gold)


func take_gold_to_town_hall() -> void:
	target = get_closest_town_hall()
	
	if target == null:
		printerr("No town halls detected on the map!")


func get_closest_town_hall() -> TownHallBuilding:
	if closest_town_hall != null:
		return closest_town_hall
	
	var closest: TownHallBuilding = null
	
	for town_hall in get_parent().get_children():
		if town_hall is TownHallBuilding and town_hall.team == team:
			if closest == null:
				closest = town_hall
			
			var closest_pos := closest.global_position
			var closest_dist := global_position.distance_squared_to(closest_pos)
			var next_dist := global_position.distance_squared_to(town_hall.global_position)
			
			if closest_dist > next_dist:
				closest = town_hall
	
	return closest


func deposit_gold() -> void:
	deposit.emit(current_gold, owner_player)
	print("deposit success ", owner_player.display_name, " has ", owner_player.gold)
	current_gold = 0


func go_to_goldmine() -> void:
	if assigned_goldmine != null and assigned_goldmine.is_depleted:
		assigned_goldmine = null
		target = null
	else:
		target = assigned_goldmine


static func create_unit() -> PeasantUnit:
	const SCENE = preload("res://Features/Objects/Units/peasant_unit.tscn")
	
	var new_unit: PeasantUnit = SCENE.instantiate()
	var unit_res: Resource = load("res://Features/Resources/peasant_unit_resource.tres")
	var combat_res: Resource = load("res://Features/Resources/peasant_combat_resource.tres")
	var object_res: Resource = load("res://Features/Resources/peasant_object_resource.tres")
	
	new_unit.unit_resource = unit_res
	new_unit.combat_resource = combat_res
	new_unit.object = object_res
	
	return new_unit
