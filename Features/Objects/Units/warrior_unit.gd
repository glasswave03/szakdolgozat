class_name WarriorUnit extends BaseUnit


func _ready() -> void:
	super()


static func create_unit() -> WarriorUnit:
	const SCENE = preload("res://Features/Objects/Units/warrior_unit.tscn")
	
	var new_unit: WarriorUnit = SCENE.instantiate()
	var unit_res: Resource = load("res://Features/Resources/warrior_unit_resource.tres")
	var combat_res: Resource = load("res://Features/Resources/warrior_combat_resource.tres")
	var object_res: Resource = load("res://Features/Resources/warrior_object_resource.tres")
	new_unit.unit_resource = unit_res
	new_unit.combat_resource = combat_res
	new_unit.object = object_res
	return new_unit

#TODO: have a UI button to turn off detection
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
