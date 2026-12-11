extends Node

signal one_player_remaining

enum Teams {
	TEAM_NEUTRAL,
	TEAM_ONE,
	TEAM_TWO,
	TEAM_THREE,
	TEAM_FOUR,
	TEAM_FIVE,
	TEAM_SIX,
}

var players: Array[Player]
var local_player: Player = null

func add_player(player: Player) -> void:
	if local_player == null:
		local_player = player
	players.append(player)
	player.lost.connect(_on_player_lost)


func add_players(_players: Array[Player]) -> void:
	players.append_array(_players)
	for player in _players:
		player.lost.connect(_on_player_lost)
		if local_player == null:
			local_player = player


func get_player_by_team(team: Teams) -> Player:
	return players.get(team)


func make_players(amount: int) -> Array[Player]:
	var result: Array[Player] = []
	
	for i in amount:
		var player: Player = Player.new()
		player.display_name = "player" + str(i+1)
		result.append(player)
	
	return result


func _on_player_lost(player: Player) -> void:
	players.erase(player)
	if players.size() == 1:
		one_player_remaining.emit()
		print(players.front().display_name, " won, only they remain!")
		return
	else:
		print(player.display_name, " lost, ", players.size(), " players remaining")
	if player == local_player:
		one_player_remaining.emit()
		print("You lost! Returning to main menu")


func print_player_stats(player: Player) -> void:
	print(player.get_stats_string())
