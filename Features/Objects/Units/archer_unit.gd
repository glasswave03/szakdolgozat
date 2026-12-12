class_name ArcherUnit extends BaseUnit

const ARROW = preload("uid://k3djstmlrtdl")

var detected_objects: Array[BaseObject] = []

@onready var detection: Area2D = $Detection
@onready var animation: AnimatedSprite2D = $Sprite


func _process(delta: float) -> void:
	super(delta)
	if not current_path.is_empty() and current_path[current_path.size()-1] != current_cell:
		animation.play("run")
	elif target == null:
		animation.play("idle")
	
	if (target == null or not is_instance_valid(target)) and not detected_objects.is_empty():
		if current_path.is_empty():
			target = detected_objects.front()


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
		current_path.clear()
		fire_arrow()
		attack_cooldown = attack_rate


func fire_arrow() -> void:
	animation.play("attack")
	var arrow := ARROW.instantiate()
	arrow.spawn_pos = global_position
	arrow.target = target
	arrow.damage = attack_damage
	add_sibling(arrow)


static func create_unit() -> ArcherUnit:
	const SCENE = preload("res://Features/Objects/Units/archer_unit.tscn")
	
	var new_unit: ArcherUnit = SCENE.instantiate()
	var combat_res: Resource = load("res://Features/Resources/archer_combat_resource.tres")
	var object_res: Resource = load("res://Features/Resources/archer_object_resource.tres")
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
		if detected_objects.is_empty():
			return
		target = detected_objects.front()
	
	if detected_objects.has(area):
		detected_objects.erase(area)
