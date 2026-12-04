## Handles the building placement on the map
class_name BuildingPlacement extends Node

const BarracksScene := preload("res://Features/Objects/Buildings/barracks_building.tscn")
const HouseScene := preload("res://Features/Objects/Buildings/house_building.tscn")
const TownHallScene := preload("res://Features/Objects/Buildings/town_hall_building.tscn")

const BUILDING_GROUND_COORDS := Vector2i(3,0)
const RUBBLE_COORDS := Vector2i(2,0)

var map: MapScene
var placing_building: bool = false
var building_preview: BaseBuilding
var mouse_pos: Vector2

@onready var tilemap := map.tilemap


func setup(_map: MapScene) -> void:
	map = _map


func _process(_delta: float) -> void:
	if not placing_building: return
	
	mouse_pos = map.camera.get_global_mouse_position()
	
	var local_pos: Vector2 = map.tilemap.to_local(mouse_pos)
	var map_pos: Vector2i = map.tilemap.local_to_map(local_pos)
	var snapped_pos: Vector2 = map.tilemap.map_to_local(map_pos)
	
	var size: Vector2 = building_preview.building_res.size
	var half_tile: Vector2 = map.tilemap.tile_set.tile_size / 2
	var offset := Vector2(size.x/2, size.y/2) - half_tile
	building_preview.position = snapped_pos + offset


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if not placing_building: return
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if not building_preview.is_overlapping:
				place_building(mouse_pos)
	
	if event is InputEventKey:
		if event.pressed and event.is_action_pressed("ui_cancel"):
			exit_preview()
		#TODO: move these into UI buttons on peasant selected
		if event.pressed and event.keycode == KEY_W:
			if not placing_building:
				building_preview = preview_building(
					BarracksScene, 
					map, 
					map.tilemap, 
					mouse_pos
					)
				placing_building = true
			
			if not PlayerManager.local_player.can_buy(building_preview):
				#exit_preview()
				printerr("cannot afford building")
		
		if event.pressed and event.keycode == KEY_E:
			if not placing_building:
				building_preview = preview_building(
					HouseScene, 
					map, 
					map.tilemap,
					mouse_pos
					)
				placing_building = true
			
			if not PlayerManager.local_player.can_buy(building_preview):
				#exit_preview()
				printerr("cannot afford building")
			
		
		if event.pressed and event.keycode == KEY_R:
			if not placing_building:
				building_preview = preview_building(
					TownHallScene, 
					map, 
					map.tilemap, 
					mouse_pos
					)
				placing_building = true
			
			if not PlayerManager.local_player.can_buy(building_preview):
				#exit_preview()
				printerr("cannot afford building")
			


func place_building(global_pos: Vector2) -> void:
	var cells: Array[Vector2i] = get_building_cells(global_pos)
	
	#TODO: make deposit work with solid tiles too
	# ? take the closest cell to the unit and offset one cell towards the unit
	# on_area_entered would handle deposit
	#make_cells_solid(cells)
	
	building_preview.setup(PlayerManager.local_player)
	print("owner: ", building_preview.owner_player)
	building_preview.placed.emit(cells)
	building_preview.modulate = Color.WHITE
	building_preview.death.connect(_on_building_destroyed.bind(building_preview))
	
	if building_preview.has_unit_factory():
		var map_ctrlr := Global.game_manager.match_controller.map_controller
		building_preview.unit_factory.unit_spawned.connect(map_ctrlr.movement._on_unit_spawned)
	
	building_preview = null
	placing_building = false


func get_building_cells(global_pos: Vector2) -> Array[Vector2i]:
	var local_pos: Vector2 = map.tilemap.to_local(global_pos)
	var coords: Vector2i = map.tilemap.local_to_map(local_pos)
	var tilesize: Vector2i = building_preview.building_res.calculate_tilesize()
	var cells: Array[Vector2i] = []
	
	for x in tilemap.get_used_rect().size.x:
		for y in tilemap.get_used_rect().size.y:
			if x >= 0 and x < tilesize.x and y >= 0 and y < tilesize.y:
				var cell_coords := Vector2i(coords.x + x, coords.y + y)
				
				cells.append(cell_coords)
	
	return cells


func make_cells_solid(cells: Array[Vector2i]) -> void:
	var map_controller := Global.game_manager.match_controller.map_controller
	
	for cell in cells:
		print(cell)
		tilemap.set_cell(cell, 0, BUILDING_GROUND_COORDS, 0)
		
		var tile_data := tilemap.get_cell_tile_data(cell)
		if tile_data == null or not tile_data.get_custom_data("walkable"):
			map_controller.astar_grid.set_point_solid(cell, true)
	


func preview_building(scene: PackedScene, parent: Node, layer: TileMapLayer, _mouse_pos: Vector2) -> BaseBuilding:
	var building := scene.instantiate()
	parent.add_child(building)
	building.position = layer.map_to_local(Vector2i(_mouse_pos))
	building.modulate = building.placement_color
	
	return building


func _on_building_destroyed(building: BaseBuilding) -> void:
	var counter := 0
	var map_controller := Global.game_manager.match_controller.map_controller
	
	for x in tilemap.get_used_rect().size.x:
		for y in tilemap.get_used_rect().size.y:
			if counter >= building.occupied_cells.size():
				return
			
			var cell := building.occupied_cells[counter]
			var tile_pos := Vector2i(
				x + tilemap.get_used_rect().position.x, 
				y + tilemap.get_used_rect().position.y
			)
			
			if tile_pos == cell:
				var tile_data := tilemap.get_cell_tile_data(cell)
				tilemap.set_cell(cell, 0, RUBBLE_COORDS, 0)
				if tile_data.get_custom_data("walkable"):
					map_controller.astar_grid.set_point_solid(cell, false)
				
				counter += 1


func exit_preview() -> void:
	if not placing_building: return
	
	building_preview.call_deferred("queue_free")
	building_preview = null
	placing_building = false
