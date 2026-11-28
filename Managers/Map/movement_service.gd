class_name MovementService extends RefCounted

var formation_type: BaseFormation
var grid: AStarGrid2D
var tilemap: TileMapLayer


func _init(
		_formation_type: BaseFormation,
		_grid: AStarGrid2D,
		_tilemap: TileMapLayer
	) -> void:
	formation_type = _formation_type
	grid = _grid
	tilemap = _tilemap

## Moves selected units in formation, sets rally point for buildings at 
## [param global_pos] snapped to the tilemap
func move_selected(objects: Array[BaseObject], global_pos: Vector2) -> void:
	var units: Array[BaseUnit] = []
	var buildings: Array[BaseBuilding] = []
	var target_cell: Vector2i = tilemap.local_to_map(tilemap.to_local(global_pos))
	
	for object: BaseObject in objects:
		if not is_instance_valid(object): continue
		
		if object is BaseUnit:
			units.append(object)
		elif object is BaseBuilding:
			buildings.append(object)
	
	if not buildings.is_empty():
		for building: BaseBuilding in buildings:
			if building.has_unit_factory():
				# converts position back to global for correct placement
				var snapped_pos := tilemap.to_global(tilemap.map_to_local(target_cell))
				building.unit_factory.set_rally_point(snapped_pos)
	
	if units.is_empty(): return
	
	var positions := formation_type.create_formation(
		units.size(),
		target_cell
	)
	
	for i in range(min(units.size(), positions.size())):
		var path := grid.get_point_path(
			tilemap.local_to_map(units[i].global_position),
			positions[i]
		).slice(1)
		
		if not path.is_empty():
			units[i].set_path(path)


func move_unit_to_target(object: BaseUnit, target: BaseObject) -> void:
	if not is_instance_valid(object) or not is_instance_valid(target): return
	
	var path := grid.get_point_path(
		tilemap.local_to_map(object.global_position),
		tilemap.local_to_map(target.global_position)
	).slice(1)
	
	if not path.is_empty():
		object.set_path(path)


func _on_unit_spawned(unit: BaseUnit, rally_pos: Vector2) -> void:
	move_selected([unit], rally_pos)


func _on_target_position_update_requested(from: BaseUnit, to: BaseObject) -> void:
	move_unit_to_target(from, to)
