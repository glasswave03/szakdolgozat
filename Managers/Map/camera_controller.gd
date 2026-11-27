class_name CameraController extends Node

const MAX_ZOOM: Vector2 = Vector2(2.0, 2.0)
const MIN_ZOOM: Vector2 = Vector2(0.5, 0.5)
#TODO: set scroll speed so that it doesn't make pixels look awful
const SCROLL_SPEED: Vector2 = Vector2(0.1, 0.1)

var camera: Camera2D
var camera_speed: float = 1000.0


func _init(_camera: Camera2D) -> void:
	camera = _camera


func _process(_delta: float) -> void:
	move_camera()


func _input(event: InputEvent) -> void:
	camera_zoom(event)


func move_camera() -> void:
	if Input.is_action_pressed("camera_left"):
		camera.global_position.x -= camera_speed * get_process_delta_time()
	if Input.is_action_pressed("camera_right"):
		camera.global_position.x += camera_speed * get_process_delta_time()
	if Input.is_action_pressed("camera_up"):
		camera.global_position.y -= camera_speed * get_process_delta_time()
	if Input.is_action_pressed("camera_down"):
		camera.global_position.y += camera_speed * get_process_delta_time()
	
	var limit := Vector2.ZERO
	var half_x: float = (get_viewport().size.x / 2) / camera.zoom.x
	var half_y: float = (get_viewport().size.y / 2) / camera.zoom.y
	var half_viewport := Vector2(half_x, half_y)
	
	limit.x = clampf(camera.global_position.x,
		camera.limit_left + half_viewport.x,
		camera.limit_right - half_viewport.x)
	limit.y = clampf(camera.global_position.y,
		camera.limit_top + half_viewport.y,
		camera.limit_bottom - half_viewport.y)
	
	camera.global_position = limit


func camera_zoom(event: InputEvent) -> void:
	if event.is_action_pressed("scroll_up") and camera.zoom <= MAX_ZOOM:
		camera.zoom += SCROLL_SPEED
	if event.is_action_pressed("scroll_down") and camera.zoom >= MIN_ZOOM:
		camera.zoom -= SCROLL_SPEED
	
	camera.zoom.x = clampf(camera.zoom.x, MIN_ZOOM.x, MAX_ZOOM.x)
	camera.zoom.y = clampf(camera.zoom.y, MIN_ZOOM.y, MAX_ZOOM.y)
