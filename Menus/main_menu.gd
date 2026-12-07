extends Control


func _on_play_pressed() -> void:
	Global.game_manager.change_scene(Global.LOBBY_MENU)


func _on_settings_pressed() -> void:
	Global.game_manager.change_scene(Global.SETTINGS_MENU)


func _on_quit_pressed() -> void:
	Global.game_manager.quit_game()
