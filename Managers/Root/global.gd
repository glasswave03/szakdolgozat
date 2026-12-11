extends Node

const MAIN_MENU: String = "res://Menus/main_menu.tscn"
const SETTINGS_MENU: String = "res://Menus/settings_menu.tscn"
const LOBBY_MENU: String = "res://Menus/lobby_menu.tscn"
const GAMEOVER_MENU: String = "res://Menus/game_over_menu.tscn"
const HOWTOPLAY_MENU: String = "res://Menus/howtoplay_menu.tscn"

const SaveLocation = "user://save.json"
const SettingsPath = "user://settings.json"

var game_manager: GameManager
var settings_data: Dictionary = {}
var contents_to_save: Dictionary = {
	"highscore": 0
}


func _ready() -> void:
	_load_settings_into(settings_data)
	Settings._set_settings()


func _save() -> void:
	var file := FileAccess.open(SaveLocation, FileAccess.WRITE)
	file.store_var(contents_to_save.duplicate())
	file.close()


func _load() -> void:
	var file := FileAccess.open(SaveLocation, FileAccess.READ)
	if file == null:
		printerr("File could not be opened: ", FileAccess.get_open_error())
		return
	
	var data: Variant = file.get_var()
	file.close()
	
	var save_data: Variant = data.duplicate()
	contents_to_save.highscore = save_data.highscore


func _save_settings(unsaved_settings: Dictionary) -> void:
	var file := FileAccess.open(SettingsPath, FileAccess.WRITE)
	file.store_var(unsaved_settings.duplicate())
	file.close()


func _load_settings_into(settings: Dictionary) -> void:
	var file := FileAccess.open(SettingsPath, FileAccess.READ)
	
	if file == null:
		printerr("File could not be opened: ", FileAccess.get_open_error())
		return
	
	var data: Dictionary = file.get_var()
	file.close()
	
	var save_data: Dictionary = data.duplicate()
	if not save_data.is_empty():
		settings.assign(save_data)
