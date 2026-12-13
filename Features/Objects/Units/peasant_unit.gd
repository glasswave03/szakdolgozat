class_name PeasantUnit extends BaseUnit

signal deposit(gold: int, to: Player)

var assigned_goldmine: GoldMine
var closest_town_hall: TownHallBuilding
var current_gold: int = 0
@export var max_gold: int = 12
@onready var animation: AnimatedSprite2D = $Sprite
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D


func _ready() -> void:
	super()
	target = get_nearest_gold_mine()


func _process(delta: float) -> void:
	super(delta)
	if not current_path.is_empty() and current_path[current_path.size()-1] != current_cell:
		animation.play("run")
	elif target == null:
		animation.play("idle")


func setup(cell_pos: Vector2i, map_controller: MapController, player: Player) -> void:
	super(cell_pos, map_controller, player)
	deposit.connect(map_controller.interactions._on_gold_deposited)


func target_check() -> void:
	if target == self or not is_instance_valid(target):
		print("invalid target, setting target to null")
		target = null
		return
	
	if global_position.distance_to(target.global_position) > attack_range:
		target_position_update_requested.emit(self, target)
		return
	
	if attack_cooldown <= 0.0:
		attack_cooldown = combat_resource.attack_rate
		
		if target.team != team and target is not GoldMine:
			animation.play("attack")
			target.take_damage(attack_damage)
		elif target is GoldMine:
			if target.is_depleted or current_gold == max_gold:
				take_gold_to_town_hall()
			
			elif current_gold < max_gold:
				animation.play("attack")
				collect_gold()
		
		elif target.team == team and target is TownHallBuilding:
			deposit_gold()
			if current_gold == 0:
				go_to_goldmine()


func collect_gold() -> void:
	var value: int = 0
	var gold_per_hit: int = int(attack_damage) * 3
	
	assigned_goldmine = target
	
	if assigned_goldmine.gold_amount <= gold_per_hit and assigned_goldmine.gold_amount > 0:
		value = assigned_goldmine.gold_amount
	elif gold_per_hit + current_gold > max_gold:
		value = (gold_per_hit + current_gold) - max_gold
	else:
		value = gold_per_hit
	
	
	assigned_goldmine.take_damage(value)
	current_gold += value


func take_gold_to_town_hall() -> void:
	target = _get_closest_town_hall()
	
	if target == null:
		printerr("No town halls detected on the map!")


func _get_closest_town_hall() -> TownHallBuilding:
	if closest_town_hall != null:
		return closest_town_hall
	
	var closest: TownHallBuilding = null
	
	for town_hall in get_parent().get_children():
		if town_hall is TownHallBuilding and town_hall.team == team:
			if closest == null:
				closest = town_hall
			
			var closest_pos: Vector2 = closest.global_position
			var next_pos: Vector2 = town_hall.global_position
			var closest_dist := global_position.distance_squared_to(closest_pos)
			var next_dist := global_position.distance_squared_to(next_pos)
			
			if closest_dist > next_dist:
				closest = town_hall
	
	return closest


func deposit_gold() -> void:
	deposit.emit(current_gold, owner_player)
	current_gold = 0


func go_to_goldmine() -> void:
	if assigned_goldmine != null and assigned_goldmine.is_depleted:
		assigned_goldmine = get_nearest_gold_mine()
	
	target = assigned_goldmine


func get_nearest_gold_mine() -> GoldMine:
	var closest: BaseObject = null
	var closest_distance: float = INF
	var mines := Global.game_manager.match_controller.map_controller.map.mines.get_children()
	for node: Node in mines:
		if not node is GoldMine:
			continue
		
		var gold_mine := node as GoldMine
		var distance := global_position.distance_squared_to(gold_mine.global_position)
		
		if distance < closest_distance:
			closest = gold_mine
			closest_distance = distance
	
	return closest


static func create_unit() -> PeasantUnit:
	const SCENE = preload("res://Features/Objects/Units/peasant_unit.tscn")
	
	var new_unit: PeasantUnit = SCENE.instantiate()
	var combat_res: Resource = load("res://Features/Resources/peasant_combat_resource.tres")
	var object_res: Resource = load("res://Features/Resources/peasant_object_resource.tres")
	
	new_unit.combat_resource = combat_res
	new_unit.object = object_res
	
	return new_unit


func _on_damaged() -> void:
	super()
	audio.play()
