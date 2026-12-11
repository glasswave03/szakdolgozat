extends Control

@onready var label: Label = $VBoxContainer/Label


func _ready() -> void:
	label.text = "GAME OVER!\nWinner: " + PlayerManager.players[0].display_name


func _on_back_button_pressed() -> void:
	Global.game_manager.change_scene(Global.MAIN_MENU)
