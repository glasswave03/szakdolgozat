extends Control

const ERROR_TIME := 2.0

@onready var pause_button: Button = $HBox/PauseButton
@onready var pause: ColorRect = $Pause
@onready var error: Label = $Error
@onready var fps_counter: Label = $FPSCounter
var current_error_time: float


func _process(delta: float) -> void:
	if Global.game_manager.current_scene != Global.game_manager.match_controller:
		pause_button.hide()
	else:
		pause_button.show()
	
	if current_error_time > 0:
		error.show()
		current_error_time -= delta
	else:
		error.hide()

func _on_pause_button_pressed() -> void:
	if get_tree().paused:
		_unpause()
	else:
		_pause()


func _on_quit_button_pressed() -> void:
	_unpause()
	Global.game_manager.change_scene(Global.MAIN_MENU)


func _pause() -> void:
	get_tree().paused = true
	pause.show()


func _unpause() -> void:
	get_tree().paused = false
	pause.hide()


func show_error(for_player: Player, ...args: Array) -> void:
	if for_player != PlayerManager.local_player:
		return
	
	error.text = ""
	for message: String in args:
		error.text += message
	
	current_error_time = ERROR_TIME
