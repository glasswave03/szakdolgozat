class_name GoldMine extends BaseObject

signal depleted

var is_depleted: bool = false

@onready var gold_amount: int = object.max_health


func _ready() -> void:
	super()
	team = PlayerManager.Teams.TEAM_NEUTRAL


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit(self, event)
		if event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
			targeted.emit(self)


func _process(_delta: float) -> void:
	if gold_amount <= 0:
		depleted.emit()


func _on_depleted() -> void:
	is_depleted = true
	modulate = Color.RED
	input_pickable = false
	print("Gold mine is empty!")


func take_damage(amount: float) -> void:
	gold_amount -= int(amount)
