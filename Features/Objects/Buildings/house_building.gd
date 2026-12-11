class_name HouseBuilding extends BaseBuilding

const EXTRA_POPULATION: int = 10

var population_bonus_applied: bool = false


func _ready() -> void:
	super()


func _on_placed(cells: Array[Vector2i]) -> void:
	super(cells)
	owner_player.max_population += EXTRA_POPULATION
	population_bonus_applied = true


func _on_death() -> void:
	if population_bonus_applied:
		owner_player.max_population -= EXTRA_POPULATION
		population_bonus_applied = false
	super()


func has_unit_factory() -> bool:
	return false
