class_name HouseBuilding extends BaseBuilding

const EXTRA_POPULATION: int = 10


func _ready() -> void:
	super()


func _on_placed(cells: Array[Vector2i]) -> void:
	super(cells)
	owner_player.max_population += EXTRA_POPULATION


func has_unit_factory() -> bool:
	return false
