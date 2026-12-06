extends Control

const MAIN_MENU: String = "res://Menus/main_menu.tscn"

@onready var players_list: ItemList = $VBoxContainer/GridContainer/PlayersList
@onready var map_selector: OptionButton = $VBoxContainer/GridContainer/MapSelector

var selected_map_id: int


func _ready() -> void:
	Global.game_manager.add_match_controller()


func _on_start_button_pressed() -> void:
	var players: Array[Player] = PlayerManager.make_players(players_list.item_count)
	selected_map_id = map_selector.get_selected_id()
	
	PlayerManager.players.clear()
	PlayerManager.add_players(players)
	
	if Global.game_manager.match_controller.setup_match(players, selected_map_id):
		queue_free()
		print("Starting match!")
	else:
		printerr("Cannot start game: player count is invalid")


func _on_add_button_pressed() -> void:
	if players_list.item_count >= 6:
		printerr("Too many players!")
		return
	players_list.add_item("BOT player " + str(players_list.item_count))


func _on_players_list_item_selected(index: int) -> void:
	players_list.remove_item(index)


func _on_back_button_pressed() -> void:
	Global.game_manager.change_scene(MAIN_MENU)


func _on_map_selector_item_selected(index: int) -> void:
	pass # Replace with function body.
