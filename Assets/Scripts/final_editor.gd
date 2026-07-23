#final_editor.gd
extends Control

const CREATOR_SCENE := "res://Scenes/game_creator.tscn"

@onready var location_label: Label = %LocationLabel
@onready var topic_input: TextEdit = %TopicInput
@onready var question_input: TextEdit = %QuestionInput
@onready var answer_input: TextEdit = %AnswerInput
@onready var back_button: Button = %BackButton


func _ready() -> void:
	location_label.text = (
		"Final Jeopardy — " + LevelDraft.level_name
	)

	topic_input.text = str(
		LevelDraft.final_jeopardy.get("topic", "")
	)
	question_input.text = str(
		LevelDraft.final_jeopardy.get("question", "")
	)
	answer_input.text = str(
		LevelDraft.final_jeopardy.get("answer", "")
	)

	back_button.pressed.connect(_save_and_return)




func _save_and_return() -> void:
	LevelDraft.final_jeopardy = {
		"topic": topic_input.text.strip_edges(),
		"question": question_input.text.strip_edges(),
		"answer": answer_input.text.strip_edges()
	}

	LevelDraft.save_draft()
	get_tree().change_scene_to_file(CREATOR_SCENE)
