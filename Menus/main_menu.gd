extends Control

const SETTINGS_MENU: String = "res://Menus/settings_menu.tscn"
const LOBBY_MENU: String = "res://Menus/lobby_menu.tscn"


func _on_play_pressed() -> void:
	Global.game_manager.change_scene(LOBBY_MENU)


func _on_settings_pressed() -> void:
	Global.game_manager.change_scene(SETTINGS_MENU)


func _on_quit_pressed() -> void:
	Global.game_manager.quit_game()
