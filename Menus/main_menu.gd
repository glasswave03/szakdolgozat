extends Control

const SettingsMenu: String = "res://Menus/settings_menu.tscn"

func _on_play_pressed() -> void:
	var players: Dictionary[int, Player] = PlayerManager.make_players(3)
	
	if Global.game_manager.start_match(players):
		queue_free()
		print("Starting match!")
	else:
		printerr("Cannot start game! Maybe too few players?")


func _on_settings_pressed() -> void:
	#Global.game_manager.change_scene(SettingsMenu)
	Global.game_manager.change_scene(SettingsMenu)


func _on_quit_pressed() -> void:
	#Global.game_manager.quit_game()
	if OS.get_name() == "Windows":
		get_tree().quit()
