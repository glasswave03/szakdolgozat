class_name HorizontalLineFormation extends BaseFormation

func create_formation(unit_count: int, origin: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for x in unit_count:
		result.append(Vector2i(origin.x + x, origin.y))

	return result
