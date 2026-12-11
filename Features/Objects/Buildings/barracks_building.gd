class_name BarracksBuilding extends BaseBuilding

@onready var unit_factory: BaseUnitFactory = $UnitFactory


func _ready() -> void:
	super()
	
	if has_unit_factory():
		unit_factory.position = Vector2.ZERO

func _on_spawn_requested() -> void:
	unit_factory.queue_unit(unit_factory.unit_scene)


func has_unit_factory() -> bool:
	return is_instance_valid(unit_factory)
