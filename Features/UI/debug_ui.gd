extends Control

@onready var pause_button: Button = $HBox/PauseButton
@onready var pause: ColorRect = $Pause


func _process(_delta: float) -> void:
	if Global.game_manager.current_scene != Global.game_manager.match_controller:
		pause_button.hide()
	else:
		pause_button.show()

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
