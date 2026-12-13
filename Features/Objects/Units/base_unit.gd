@abstract
class_name BaseUnit extends BaseObject

signal target_position_update_requested(from: BaseUnit, to: BaseObject)

@export var combat_resource: Resource
@export var move_speed: float
@export var population: int
@export var spawn_time: float

var is_set_up: bool = false
var target: BaseObject = null
var attack_cooldown: float
var current_cell: Vector2
var next_cell: Vector2
var current_path: PackedVector2Array
var current_path_index: int


@onready var attack_damage: float = combat_resource.attack_damage
@onready var attack_rate: float = combat_resource.attack_rate
@onready var attack_range: float = combat_resource.attack_range
@onready var armor: float = combat_resource.armor


func _ready() -> void:
	health = object.max_health
	$HealthBar.max_value = object.max_health
	$HealthBar.value = health
	
	var group_name: StringName = object.get_group_name()
	add_to_group(group_name)
	
	if object.selectable:
		add_to_group("Selectable", true)


func setup(cell_pos: Vector2i, map_controller: MapController, player: Player) -> void:
	clicked.connect(map_controller.selection._on_object_clicked)
	targeted.connect(map_controller.interactions._on_object_targeted)
	target_position_update_requested.connect(map_controller.movement._on_target_position_update_requested)
	
	if player != null:
		team = player.team
		owner_player = player
		increment_player_stat()
		$TeamColor.color = owner_player.get_color()
	
	current_cell = cell_pos
	is_set_up = true


func _draw() -> void:
	draw_rect(selection_rect, selection_color, false, selection_width)


func _process(delta: float) -> void:
	assert(is_set_up, "Unit is not set up")
	
	if attack_cooldown > 0:
		attack_cooldown -= delta
	
	if target != null:
		#TODO: await animation before moving/attacking again
		target_check()
	
	if not current_path.is_empty() and current_path[current_path.size()-1] == current_cell:
		if target == null:
			current_path.clear()
	
	if current_path.is_empty() or current_path_index >= current_path.size():
		return
	
	
	next_cell = current_path[current_path_index]
	
	global_position = global_position.move_toward(next_cell, move_speed * delta)
	
	if global_position.is_equal_approx(next_cell):
		current_path_index += 1
		current_cell = next_cell


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit(self, event)
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			targeted.emit(self)
			get_tree().get_root().set_input_as_handled()


func set_path(path: PackedVector2Array) -> void:
	current_path = path
	current_path_index = 0
	#TODO: animations


@abstract func target_check() -> void


func take_damage(amount: float) -> void:
	var dmg_reduction := armor / (armor + 15.0)
	var actual_damage := amount * (1.0 - dmg_reduction)
	health -= actual_damage


func _on_damaged() -> void:
	$HealthBar.value = health


func _on_death() -> void:
	decrement_player_stat()
	deselect()
	call_deferred("queue_free")
	#TODO: instead of queue_free, state should be set to dead,
	# play death animation, after anim it disappears and then queue_free
	if owner_player.units < 0:
		printerr("something went wrong")
	if owner_player.units == 0 and owner_player.buildings == 0:
		owner_player.lose()
	print("Unit died")


func increment_player_stat() -> void:
	if owner_player != null and not is_counted:
		owner_player.units += 1
		owner_player.population += population
		print(owner_player.get_stats_string())
		is_counted = true
	else:
		printerr(object.name, " has no owner or has already been counted")


func decrement_player_stat() -> void:
	if owner_player != null and is_counted:
		owner_player.units -= 1
		owner_player.population -= population
		print(owner_player.get_stats_string())
		is_counted = false
	else:
		printerr(object.name, " has no owner or has already been counted")
