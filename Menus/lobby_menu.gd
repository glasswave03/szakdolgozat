extends Control

@onready var players_list: ItemList = $VBoxContainer/PlayersList
@onready var map_selector: OptionButton = $VBoxContainer/GridContainer/MapSelector
@onready var error: Label = $MarginContainer/Error
@onready var players_label: Label = $VBoxContainer/GridContainer/PlayersLabel
@onready var player_button: Button = $VBoxContainer/GridContainer/PlayerButton

var selected_map_id: int


func _ready() -> void:
	Global.game_manager.add_match_controller()
	error.hide()
	player_button.disabled = true


func _on_start_button_pressed() -> void:
	var players: Array[Player] = PlayerManager.make_players(players_list.item_count)
	selected_map_id = map_selector.get_selected_id()

	for i in players.size():
		players[i].display_name = players_list.get_item_text(i)
		players[i].is_ai = players[i].display_name.begins_with("BOT")
	
	PlayerManager.players.clear()
	PlayerManager.local_player = null
	PlayerManager.add_players(players)
	
	if Global.game_manager.match_controller.setup_match(players, selected_map_id):
		queue_free()
		print("Starting match!")
	else:
		error.text = "Cannot start game: player count is invalid"
		error.show()


func _on_add_button_pressed() -> void:
	if players_list.item_count >= 6:
		printerr("Too many players!")
		return
	players_list.add_item("BOT player " + str(players_list.item_count))


func _on_players_list_item_selected(index: int) -> void:
	if index == 0:
		player_button.disabled = false
	players_list.remove_item(index)


func _on_back_button_pressed() -> void:
	Global.game_manager.match_controller.queue_free()
	Global.game_manager.change_scene(Global.MAIN_MENU)


func _on_map_selector_item_selected(index: int) -> void:
	match index:
		0:
			players_label.text = "Players (max 4):"
		1:
			players_label.text = "Players (max 2):"


func _on_player_button_pressed() -> void:
	players_list.clear()
	players_list.add_item("You")
	player_button.disabled = true
