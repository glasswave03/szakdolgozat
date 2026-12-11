class_name InteractionService extends RefCounted

var units: Array[BaseUnit]


func _on_object_targeted(object: BaseObject) -> void:
	for unit: BaseUnit in units:
		if is_instance_valid(unit) and is_instance_valid(object):
			unit.target = object
			
			if unit == object: 
				unit.target = null


func _on_selection_changed(selection: Array[BaseObject]) -> void:
	units.clear()
	for unit in selection:
		if unit is BaseUnit:
			units.append(unit)


func _on_gold_deposited(amount: int, player: Player) -> void:
	player.gold += amount
