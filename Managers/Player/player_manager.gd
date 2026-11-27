extends Node

enum Teams {
	TEAM_NEUTRAL,
	TEAM_ONE,
	TEAM_TWO,
	TEAM_THREE,
	TEAM_FOUR,
	TEAM_FIVE,
	TEAM_SIX,
}

var players: Dictionary[int, Player]

func add_player(id: int, player: Player) -> void:
	players.set(id, player)


func get_player_by_team(team: Teams) -> Player:
	return players.get(team)


func make_players(amount: int) -> Dictionary[int, Player]:
	var result: Dictionary[int, Player] = {}
	
	for i in amount:
		var player: Player = Player.new()
		player.display_name = "player" + str(i)
		result.set(i, player)
	
	return result


func print_player_stats(player: Player) -> void:
	print(player.get_stats_string())
