#question_editor.gd
extends Control
const CREATOR_SCENE := "res://Scenes/game_creator.tscn"

@onready var location_label: Label = %LocationLabel
@onready var question_input: TextEdit = %QuestionInput
@onready var answer_input: TextEdit = %AnswerInput


func _ready() -> void:
	var column := LevelDraft.selected_category
	var row := LevelDraft.selected_question
	var clue: Dictionary = LevelDraft.clues[column][row]
	
	var category_name := str(LevelDraft.category_names[column])
	if category_name.is_empty():
		category_name = "Category %d" % (column + 1)
	location_label.text = "%s — $%d" % [category_name,int(clue["value"])]
	question_input.text = str(clue["question"])
	answer_input.text = str(clue["answer"])

	%BackButton.pressed.connect(_save_and_return)

func _save_and_return() -> void:
	var column := LevelDraft.selected_category
	var row := LevelDraft.selected_question

	LevelDraft.clues[column][row]["question"] = (
		question_input.text.strip_edges()
	)
	LevelDraft.clues[column][row]["answer"] = (
		answer_input.text.strip_edges()
	)

	LevelDraft.save_draft()
	get_tree().change_scene_to_file(CREATOR_SCENE)
