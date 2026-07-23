#category_editor.gd
extends Control

const CREATOR_SCENE := "res://Scenes/game_creator.tscn"
@onready var category_input: TextEdit = %CategoryInput


func _ready() -> void:
	var column := LevelDraft.selected_category

	category_input.text = str(
		LevelDraft.category_names[column]
	)

	category_input.grab_focus()
	category_input.select_all()

	%BackButton.pressed.connect(_save_and_return)


func _save_and_return() -> void:
	var column := LevelDraft.selected_category

	LevelDraft.category_names[column] = (
		category_input.text.strip_edges()
	)

	LevelDraft.save_draft()
	get_tree().change_scene_to_file(CREATOR_SCENE)
