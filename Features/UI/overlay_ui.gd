extends Control

signal spawn_peasant_requested(buildings: Array[TownHallBuilding])
signal spawn_warrior_requested(buildings: Array[BarracksBuilding])
signal spawn_archer_requested(buildings: Array[BarracksBuilding])
signal destroy_requested(buildings: Array[BaseBuilding])
signal detection_toggle_requested(units: Array[BaseUnit])
signal barracks_requested
signal house_requested
signal town_hall_requested

@onready var warrior_buttons: GridContainer = $Layout/ButtonUI/WarriorButtons
@onready var barracks_buttons: GridContainer = $Layout/ButtonUI/BarracksButtons
@onready var town_hall_buttons: GridContainer = $Layout/ButtonUI/TownHallButtons
@onready var house_buttons: GridContainer = $Layout/ButtonUI/HouseButtons
@onready var buildings_buttons: GridContainer = $Layout/ButtonUI/BuildingsButtons
@onready var button_ui: Control = $Layout/ButtonUI
@onready var unit_ui: Control = $Layout/UnitUI
@onready var unit_grid: GridContainer = $Layout/UnitUI/Grid
@onready var gold: Label = $Layout/Resources/HBoxContainer/Gold
@onready var population: Label = $Layout/Resources/HBoxContainer/Population
@onready var map_controller := Global.game_manager.match_controller.map_controller

var has_unit := false
var units: Array[BaseUnit] = []
var buildings: Array[BaseBuilding] = []
var unit_buttons: Array[Button] = []


func _ready() -> void:
	hide_button_ui()
	buildings_buttons.show()
	unit_ui.hide()


func _process(_delta: float) -> void:
	var player_gold: String = str(PlayerManager.local_player.gold)
	var player_pop: String = str(PlayerManager.local_player.population)
	var player_max_pop: String = str(PlayerManager.local_player.max_population)
	
	gold.text = "Gold: " + player_gold
	population.text = "Population: " + player_pop + "/" + player_max_pop
	
	if PlayerManager.local_player.is_ai:
		buildings_buttons.hide()


func _on_spawn_peasant_button_pressed() -> void:
	var town_halls: Array[TownHallBuilding] = get_town_halls()
	spawn_peasant_requested.emit(town_halls)


func _on_destroy_button_pressed() -> void:
	destroy_requested.emit(buildings)


func _on_toggle_button_pressed() -> void:
	var soldiers: Array[BaseUnit] = []
	for unit: BaseUnit in units:
		if unit is WarriorUnit or unit is ArcherUnit:
			soldiers.append(unit)
	
	detection_toggle_requested.emit(soldiers)


func _on_selection_changed(objects: Array[BaseObject]) -> void:
	has_unit = false
	units = []
	buildings = []
	
	hide_button_ui()
	clear_unit_buttons()
	
	if objects.is_empty():
		buildings_buttons.show()
	
	for object: BaseObject in objects:
		if object is BaseBuilding:
			buildings.append(object)
			if object is TownHallBuilding:
				town_hall_buttons.show()
			elif object is BarracksBuilding:
				barracks_buttons.show()
			elif object is HouseBuilding:
				house_buttons.show()
			
		elif object is BaseUnit:
			has_unit = true
			units.append(object)
			if object is WarriorUnit or object is ArcherUnit:
				warrior_buttons.show()
	
	for unit: BaseUnit in units:
		make_unit_button(unit)
	
	unit_ui.visible = has_unit


func make_unit_button(unit: BaseUnit) -> void:
	var button: Button = Button.new()
	button.text = unit.object.name
	var button_press: Callable = map_controller.selection._on_unit_button_pressed
	button.pressed.connect(button_press.bind(unit))
	unit_grid.add_child(button)
	unit_buttons.append(button)


func hide_button_ui() -> void:
	for child in button_ui.get_children():
		child.hide()


func clear_unit_buttons() -> void:
	for button in unit_grid.get_children():
		button.queue_free()


func _on_spawn_warrior_button_pressed() -> void:
	var barracks: Array[BarracksBuilding] = get_barracks()
	spawn_warrior_requested.emit(barracks)


func _on_spawn_archer_button_pressed() -> void:
	var barracks: Array[BarracksBuilding] = get_barracks()
	spawn_archer_requested.emit(barracks)


func get_town_halls() -> Array[TownHallBuilding]:
	var town_halls: Array[TownHallBuilding] = []
	for building in buildings:
		if building is TownHallBuilding:
			town_halls.append(building)
	return town_halls


func get_barracks() -> Array[BarracksBuilding]:
	var barracks: Array[BarracksBuilding] = []
	for building in buildings:
		if building is BarracksBuilding:
			barracks.append(building)
	return barracks


func _on_barracks_button_pressed() -> void:
	barracks_requested.emit()


func _on_house_button_pressed() -> void:
	house_requested.emit()


func _on_town_hall_button_pressed() -> void:
	town_hall_requested.emit()
