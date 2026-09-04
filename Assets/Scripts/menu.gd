#menu.gd
extends Control




func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_create_level_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/create_level.tscn")



func _on_select_level_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/level_select.tscn")
