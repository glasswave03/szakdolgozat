class_name GameManager extends Node

const FPS_TIMER_LIMIT: float = 1.0
const MAIN_MENU: String = "res://Menus/main_menu.tscn"

@export var scene: Node

var fps_timer: float = 0.0
var match_controller: MatchController

@onready var current_scene: Node = $MainMenu
@onready var fps_label: Label = $Debug/UI/FPSCounter


func _ready() -> void:
	Global.game_manager = self


func _process(delta: float) -> void:
	fps_timer += delta
	if fps_timer > FPS_TIMER_LIMIT:
		fps_timer = 0.0
		fps_label.text = "FPS: " + str(Engine.get_frames_per_second())


func start_match(players: Array[Player]) -> bool:
	match_controller = MatchController.new()
	add_child(match_controller)
	current_scene = match_controller
	
	return match_controller.setup_match(players)


func end_match() -> void:
	change_scene(MAIN_MENU)
	print("Match ended, returning to main menu")


func change_scene(path: String) -> void:
	current_scene.queue_free()
	current_scene = load(path).instantiate()
	add_child(current_scene)


func quit_game() -> void:
	if OS.get_name() == "Web":
		printerr("Can't quit in web")
	else:
		get_tree().quit()
