class_name WarriorUnit extends BaseUnit

@onready var detection: Area2D = $Detection
var detected_objects: Array[BaseObject] = []
@onready var animation: AnimatedSprite2D = $Sprite


func _ready() -> void:
	super()


func _process(delta: float) -> void:
	super(delta)
	
	if (target == null or not is_instance_valid(target)) and not detected_objects.is_empty():
		if current_path.is_empty():
			target = detected_objects.front()
	
	if not current_path.is_empty() and current_path[current_path.size()-1] != current_cell:
		animation.play("run")
	elif target == null:
		animation.play("idle")


static func create_unit() -> WarriorUnit:
	const SCENE = preload("res://Features/Objects/Units/warrior_unit.tscn")
	
	var new_unit: WarriorUnit = SCENE.instantiate()
	var combat_res: Resource = load("res://Features/Resources/warrior_combat_resource.tres")
	var object_res: Resource = load("res://Features/Resources/warrior_object_resource.tres")
	new_unit.combat_resource = combat_res
	new_unit.object = object_res
	return new_unit


func _on_detection_area_entered(area: Area2D) -> void:
	if area is BaseBuilding or area is BaseUnit:
		if area.team != team:
			if target == null or not is_instance_valid(target):
				target = area
			detected_objects.append(area)


func _on_detection_area_exited(area: Area2D) -> void:
	if detected_objects.is_empty() or not detected_objects.has(area as BaseObject):
		target = null
		return
	
	if area == target:
		target = null
		detected_objects.erase(area)
		
		if not detected_objects.is_empty():
			target = detected_objects.front()
	
	if detected_objects.has(area):
		detected_objects.erase(area)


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
		animation.play("attack")
		target.take_damage(attack_damage)
		attack_cooldown = attack_rate
