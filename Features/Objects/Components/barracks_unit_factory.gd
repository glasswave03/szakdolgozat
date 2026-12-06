extends BaseUnitFactory


func _ready() -> void:
	super()
	spawn_time = 5.0


func queue_unit() -> void:
	if spawn_queue.size() >= QUEUE_LIMIT:
		printerr("reached max amount of units in queue!")
		return
	
	var unit: WarriorUnit = create_warrior()
	var queued_pop: int = unit.population * spawn_queue.size() + unit.population
	var has_pop: bool = PlayerManager.local_player.population + queued_pop <= PlayerManager.local_player.max_population
	
	if not PlayerManager.local_player.can_afford(unit) or not has_pop:
		unit.queue_free()
		return
	else:
		PlayerManager.local_player.pay_for(unit)
	
	spawn_queue.push_back(unit)
	print("queued warrior")
	
	if timer.is_stopped():
		timer.start(spawn_time)


func create_warrior() -> WarriorUnit:
	var new_warrior: WarriorUnit = WarriorUnit.create_unit()
	return new_warrior
