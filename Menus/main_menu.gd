extends Control

const SETTINGS_MENU: String = "res://Menus/settings_menu.tscn"

func _on_play_pressed() -> void:
	var players: Array[Player] = PlayerManager.make_players(2)
	
	PlayerManager.players.clear()
	PlayerManager.add_players(players)
	
	if Global.game_manager.start_match(players):
		queue_free()
		print("Starting match!")
	else:
		printerr("Cannot start game! Maybe too few players?")


func _on_settings_pressed() -> void:
	Global.game_manager.change_scene(SETTINGS_MENU)


func _on_quit_pressed() -> void:
	Global.game_manager.quit_game()
