class_name SelectionManager extends Node

signal changed(objects: Array[BaseObject])

var selected_rect : Rect2:
	set(value):
		selected_rect = value
		check_unit()

var selected_objects : Array[BaseObject]


func check_unit() -> void:
	selected_objects = []
	for object: BaseObject in get_tree().get_nodes_in_group("Selectable"):
		var object_pos: Vector2 = object.global_position
		#TODO: check for an area instead of a point
		if selected_rect.has_point(object_pos):
			object.select()
		else:
			object.deselect()


func clear_freed_objects() -> void:
	var new_selected_objects: Array[BaseObject] = []
	for unit: BaseObject in selected_objects:
		if unit != null and is_instance_valid(unit):
			new_selected_objects.append(unit)
	selected_objects = new_selected_objects


func clear_selection() -> void:
	for object: BaseObject in selected_objects:
		if is_instance_valid(object):
			object.deselect()
	
	selected_objects.clear()


func add_to_selection(object: BaseObject) -> void:
	if not can_select(object):
		return
	
	clear_freed_objects()
	object.select()
	selected_objects.append(object)


func remove_from_selection(object: BaseObject) -> void:
	clear_freed_objects()
	object.deselect()
	selected_objects.erase(object)


func select_all_of_same_type(object_type: String) -> void:
	clear_selection()
	
	for object: BaseObject in get_tree().get_nodes_in_group("Selectable"):
		if can_select(object) and object.object.name == object_type:
			add_to_selection(object)


func select_single(object: BaseObject) -> void:
	clear_selection()
	
	add_to_selection(object)


func select_objects(objects: Array[BaseObject]) -> void:
	clear_selection()
	
	for object: BaseObject in objects:
		add_to_selection(object)
	
	changed.emit(selected_objects)


func _on_dragbox_released(rect: Rect2) -> void:
	var objects: Array[BaseObject] = []
	
	selected_rect = rect
	#TODO: if the selection has units, only select units
	#TODO: if the selection doesnt have units and has multiple buildings, only select the first building
	for object: BaseObject in get_tree().get_nodes_in_group("Selectable"):
		if can_select(object) and object.select_mode:
			objects.append(object)
		else:
			object.deselect()
	
	select_objects(objects)


func _on_object_clicked(object: BaseObject, event: InputEventMouseButton) -> void:
	if not can_select(object):
		return
	
	if event.double_click:
		var type: String = object.object.name
		select_all_of_same_type(type)
	else:
		if event.ctrl_pressed:
			if not object in selected_objects:
				add_to_selection(object)
			else:
				remove_from_selection(object)
		
		else:
			select_single(object)
	
	changed.emit(selected_objects)


func _on_unit_button_pressed(unit: BaseUnit) -> void:
	select_single(unit)
	
	changed.emit(selected_objects)


func can_select(object: BaseObject) -> bool:
	return object.belongs_to_local_player()
