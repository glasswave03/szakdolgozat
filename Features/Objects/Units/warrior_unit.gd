class_name WarriorUnit extends BaseUnit

@onready var detection: Area2D = $Detection


func _ready() -> void:
	super()


static func create_unit() -> WarriorUnit:
	const SCENE = preload("res://Features/Objects/Units/warrior_unit.tscn")
	
	var new_unit: WarriorUnit = SCENE.instantiate()
	var combat_res: Resource = load("res://Features/Resources/warrior_combat_resource.tres")
	var object_res: Resource = load("res://Features/Resources/warrior_object_resource.tres")
	new_unit.combat_resource = combat_res
	new_unit.object = object_res
	return new_unit


func _on_detection_area_entered(area: Area2D) -> void:
	if area is BaseUnit:
		if area.team != team and (target == null or not is_instance_valid(target)):
			target = area


func _on_detection_area_exited(area: Area2D) -> void:
	if area == target:
		target = null


func _on_area_entered(area: Area2D) -> void:
	if area is BaseUnit:
		if area.team != team and (target == null or not is_instance_valid(target)):
			target = area


func _on_area_exited(area: Area2D) -> void:
	if area == target:
		target = null


func target_check() -> void:
	if target == self or target is GoldMine or not is_instance_valid(target):
		print("invalid target, setting target to null")
		target = null
		return
	
	if target.team == team:
		target_position_update_requested.emit(self, target)
		return
	
	if global_position.distance_to(target.global_position) > attack_range:
		target_position_update_requested.emit(self, target)
	elif attack_cooldown <= 0:
		target.take_damage(attack_damage)
		attack_cooldown = attack_rate
