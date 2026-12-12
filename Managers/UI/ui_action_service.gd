class_name UIActionService extends RefCounted


func spawn_peasant(buildings: Array[TownHallBuilding]) -> void:
	for building: TownHallBuilding in buildings:
		if not is_instance_valid(building):
			printerr("Building not found!")
			continue
		if building.has_unit_factory():
			building.unit_factory.queue_unit("Peasant")


func spawn_warrior(buildings: Array[BarracksBuilding]) -> void:
	for building: BarracksBuilding in buildings:
		if not is_instance_valid(building):
			printerr("Building not found!")
			continue
		if building.has_unit_factory():
			building.unit_factory.queue_unit("Warrior")


func spawn_archer(buildings: Array[BarracksBuilding]) -> void:
	for building: BarracksBuilding in buildings:
		if not is_instance_valid(building):
			printerr("Building not found!")
			continue
		if building.has_unit_factory():
			building.unit_factory.queue_unit("Archer")


func destroy_selected_buildings(buildings: Array[BaseBuilding]) -> void:
	for building: BaseBuilding in buildings:
		if not is_instance_valid(building):
			printerr("Building not found!")
			return
		building.health = 0.0


func toggle_detection(soldiers: Array[BaseUnit]) -> void:
	var first: BaseUnit = soldiers.front()
	var toggle: bool = first.detection.monitoring
	
	for unit in soldiers:
		unit.detection.monitoring = !toggle


func preview_barracks() -> void:
	pass


func preview_house() -> void:
	pass


func preview_town_hall() -> void:
	pass
