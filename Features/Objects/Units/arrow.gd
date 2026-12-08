extends Area2D

@export var speed: float = 400

var spawn_pos: Vector2
var target: BaseObject
var shooter: ArcherUnit


func _ready() -> void:
	global_position = spawn_pos


func _process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	
	global_position = global_position.move_toward(target.global_position, speed * delta)
	global_rotation = global_position.angle_to_point(target.global_position)

func _on_area_entered(area: Area2D) -> void:
	if area == target:
		target.take_damage(shooter.attack_damage)
		call_deferred("queue_free")
