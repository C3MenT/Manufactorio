extends Node
class_name MainMenu

var GameScene : PackedScene = preload("res://resource/scenes/game_main.tscn")

func _on_b_new_game_pressed() -> void:
	print_debug(get_tree().change_scene_to_packed(GameScene))
