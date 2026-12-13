## Controls every map-related object while players are in a match.
##
## Initiates everything required by the player to play.
class_name MapController extends Node2D

var map: MapScene
var tilemap: TileMapLayer
var camera: Camera2D
var camera_controller: CameraController

var selection: SelectionManager
var groups: GroupManager
var formations: BaseFormation
var movement: MovementService
var dragbox: DragboxService
var placement: BuildingPlacement
var interactions: InteractionService

var canvas: CanvasLayer
var ui: Control
var ui_actions: UIActionService

var tile_size: int
@onready var astar_grid: AStarGrid2D = AStarGrid2D.new()


func setup(_map: PackedScene) -> void:
	map = _map.instantiate()
	tile_size = map.settings.tile_size
	tilemap = map.tilemap
	camera = map.camera
	add_child(map)
	
	add_camera_controller()
	
	#TODO: formation should be settable instead of being hardcoded
	formations = SquareFormation.new()
	movement = MovementService.new(formations, astar_grid, tilemap)
	dragbox = DragboxService.new(camera)
	add_child(dragbox)
	
	selection = SelectionManager.new()
	groups = GroupManager.new()
	placement = BuildingPlacement.new()
	placement.setup(map)
	add_child(selection)
	add_child(groups)
	add_child(placement)
	
	interactions = InteractionService.new()
	
	dragbox.released.connect(selection._on_dragbox_released)
	
	astar_grid_setup()
	
	make_ui()
	
	map.setup_objects()
	map.setup_spawn_points()


func add_camera_controller() -> void:
	camera_controller = CameraController.new(camera)
	add_child(camera_controller)


func astar_grid_setup() -> void:
	var offset: int = tile_size / 2
	
	astar_grid.region = tilemap.get_used_rect()
	astar_grid.cell_size = Vector2(tile_size, tile_size)
	astar_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar_grid.jumping_enabled = false
	astar_grid.offset = Vector2(offset, offset)
	astar_grid.update()
	
	for x in tilemap.get_used_rect().size.x:
		for y in tilemap.get_used_rect().size.y:
			var tile_pos := Vector2i(
				x + tilemap.get_used_rect().position.x,
				y + tilemap.get_used_rect().position.y
			)
			var tile_data := tilemap.get_cell_tile_data(tile_pos)
			
			if tile_data == null or not tile_data.get_custom_data("walkable"):
				astar_grid.set_point_solid(tile_pos, true)


func make_ui() -> void:
	canvas = CanvasLayer.new()
	canvas.name = "UserInterface"
	add_child(canvas)
	ui = preload("res://Features/UI/overlay_ui.tscn").instantiate()
	ui.name = "OverlayUI"
	canvas.add_child(ui)
	
	var ui_selection_changed: Callable = ui._on_selection_changed
	selection.changed.connect(ui_selection_changed)
	selection.changed.connect(interactions._on_selection_changed)
	
	ui_actions = UIActionService.new()
	
	ui.spawn_peasant_requested.connect(ui_actions.spawn_peasant)
	ui.spawn_warrior_requested.connect(ui_actions.spawn_warrior)
	ui.spawn_archer_requested.connect(ui_actions.spawn_archer)
	ui.destroy_requested.connect(ui_actions.destroy_selected_buildings)
	ui.detection_toggle_requested.connect(ui_actions.toggle_detection)
	
	ui.barracks_requested.connect(placement.preview_barracks)
	ui.house_requested.connect(placement.preview_house)
	ui.town_hall_requested.connect(placement.preview_town_hall)


func spawn_starting_peasants(player: Player, counter: int) -> void:
	for p in range(map.settings.starting_peasants):
		var peasant := PeasantUnit.create_unit()
		var local_pos := map.tilemap.to_local(peasant.global_position)
		var tile_pos := map.tilemap.local_to_map(local_pos)
		
		peasant.global_position = map.spawn_points[counter]
		peasant.setup(tile_pos, self, player)
		
		map.add_child(peasant, true)


func spawn_starting_town_hall(player: Player, counter: int) -> void:
	const TOWN_HALL_SCENE: PackedScene = preload("res://Features/Objects/Buildings/town_hall_building.tscn")
	var town_hall: TownHallBuilding = TOWN_HALL_SCENE.instantiate()
	map.add_child(town_hall, true)
	town_hall.global_position = map.spawn_points[counter]
	town_hall.setup(player)
	town_hall.placed.emit(town_hall.occupied_cells)
	town_hall.death.connect(placement._on_building_destroyed.bind(town_hall))
	town_hall.unit_factory.unit_spawned.connect(movement._on_unit_spawned)


func add_computer_player(player: Player) -> void:
	var controller := ComputerPlayerController.new()
	controller.setup(player, self)
	add_child(controller)


func _unhandled_input(event: InputEvent) -> void:
	var mouse_pos: Vector2 = camera.get_global_mouse_position()
	
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			for object: BaseObject in selection.selected_objects:
				if is_instance_valid(object):
					if object is BaseUnit:
						object.target = null
					
					movement.move_selected(selection.selected_objects, mouse_pos)
	
	if event is InputEventKey:
		if event.pressed:
			groups.handle_group_input(event as InputEventKey, selection)
		
		# Debug features
		#TODO: somehow debug features were available in release builds, fix that
		# until then, it will be commented out
		#if OS.has_feature("debug"):
			#if event.pressed and event.keycode == KEY_Q:
				#map.add_child(debug_spawn_warrior(mouse_pos))
			#if event.pressed and event.keycode == KEY_A:
				#map.add_child(debug_spawn_archer(mouse_pos))


func debug_spawn_warrior(mouse_pos: Vector2) -> WarriorUnit:
	var unit_scene := load("res://Features/Objects/Units/warrior_unit.tscn")
	var new_unit: WarriorUnit = unit_scene.instantiate()
	var player := PlayerManager.local_player
	
	new_unit.setup(tilemap.to_local(tilemap.local_to_map(mouse_pos)), self, player)
	new_unit.global_position = mouse_pos
	
	return new_unit


func debug_spawn_archer(mouse_pos: Vector2) -> ArcherUnit:
	var unit_scene := load("res://Features/Objects/Units/archer_unit.tscn")
	var new_unit: ArcherUnit = unit_scene.instantiate()
	var player := PlayerManager.local_player
	
	new_unit.setup(tilemap.to_local(tilemap.local_to_map(mouse_pos)), self, player)
	new_unit.global_position = mouse_pos
	
	return new_unit
