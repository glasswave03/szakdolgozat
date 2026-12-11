@abstract
class_name BaseBuilding extends BaseObject

signal placed(cells: Array[Vector2i])

@export var building_res: Resource

var is_overlapping: bool = false
var overlap_counter: int = 0
var overlap_color: Color = Color(1, 0, 0, 0.3)
var placement_color: Color = Color(1, 1, 1, 0.3)
var team: PlayerManager.Teams
var occupied_cells: Array[Vector2i]


func _ready() -> void:
	var group_name: StringName = object.get_group_name()
	add_to_group(group_name)
	
	health = object.max_health
	$HealthBar.max_value = object.max_health
	$HealthBar.value = health
	$HealthBar.visible = false
	
	if object.selectable:
		add_to_group("Selectable", true)


func setup(player: Player) -> void:
	owner_player = player
	team = player.team
	increment_player_stat()


func _on_damaged() -> void:
	$HealthBar.value = health


func take_damage(amount: float) -> void:
	health -= amount


func destroy() -> void:
	#TODO: disable interaction and await animations
	death.emit()


func _on_death() -> void:
	deselect()
	call_deferred("queue_free")
	#TODO: set cells under building to be walkable again
	# ! this is currently being done by building_placement.gd
	# ? decide if placement should be done explicitly in the building or by the placement script
	if owner_player.buildings < 0:
		printerr("something went wrong")
	if owner_player.units == 0 and owner_player.buildings == 0:
		owner_player.lose()
	
	decrement_player_stat()
	print(object.name, " destroyed")


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit(self, event)
		
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			#TODO: maybe this isnt how this should be done?
			targeted.emit(self)


func increment_player_stat() -> void:
	var mutex := Mutex.new()
	var player_buildings := owner_player.buildings
	
	if owner_player != null:
		mutex.lock()
		player_buildings += 1
		owner_player.buildings = player_buildings
		mutex.unlock()
		print(owner_player.get_stats_string())
	else:
		printerr(object.name, " has no owner!")


func decrement_player_stat() -> void:
	var mutex := Mutex.new()
	var player_buildings := owner_player.buildings
	
	if owner_player != null:
		mutex.lock()
		player_buildings -= 1
		owner_player.buildings = player_buildings
		mutex.unlock()
		print(owner_player.get_stats_string())
	else:
		printerr(object.name, " has no owner!")

@abstract func has_unit_factory() -> bool


#region placement
func _process(_delta: float) -> void:
	if not monitoring: return
	
	if overlap_counter > 0:
		is_overlapping = true
		modulate = overlap_color
	else:
		is_overlapping = false
	
	if not is_overlapping and monitoring:
		modulate = placement_color


func _on_placed(cells: Array[Vector2i]) -> void:
	var map_controller := Global.game_manager.match_controller.map_controller
	var clicked_func: Callable = map_controller.selection._on_object_clicked
	var targeted_func: Callable = map_controller.interactions._on_object_targeted
	
	occupied_cells = cells
	clicked.connect(clicked_func)
	targeted.connect(targeted_func)

	monitoring = false
	modulate = Color.WHITE
	$HealthBar.visible = true


func _on_area_entered(area: Node2D) -> void:
	overlap_counter += 1
	print("overlapping with ", overlap_counter, " objects, detected ", area)


func _on_area_exited(area: Node2D) -> void:
	overlap_counter -= 1
	print("overlap exited: ", area)


func _on_body_entered(body: Node2D) -> void:
	overlap_counter += 1
	print("overlapping with ", overlap_counter, " objects, detected ", body)


func _on_body_exited(body: Node2D) -> void:
	overlap_counter -= 1
	print("overlap exited: ", body)
#endregion
