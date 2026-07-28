# final_question.gd
extends Control

const END_SCENE := "res://Scenes/results.tscn"

const BOARD_FONT: Font = preload(
	"res://Assets/fonts/ARLRDBD.TTF"
)

@onready var team_list: VBoxContainer = %TeamList
@onready var question_display: RichTextLabel = %Question
@onready var reveal_button: Button = %RevealAnswerButton

@onready var location_label: Label = (
	$MarginContainer4/LocationLabel
)

var current_question := ""
var current_answer := ""
var answer_revealed := false

var scoring_rows: Array[Control] = []
var required_team_ids: Array[int] = []
var judged_team_ids: Dictionary = {}


func _ready() -> void:
	current_question = str(
		LevelDraft.final_jeopardy.get("question", "")
	)
	current_answer = str(
		LevelDraft.final_jeopardy.get("answer", "")
	)

	location_label.text = "Final Jeopardy Question"
	question_display.text = current_question
	reveal_button.text = "Reveal Answer"

	refresh_team_list()


func refresh_team_list() -> void:
	scoring_rows.clear()
	required_team_ids.clear()
	judged_team_ids.clear()

	for child in team_list.get_children():
		team_list.remove_child(child)
		child.queue_free()

	for team in GameInformation.teams:
		create_team_display(team)


func create_team_display(team: Dictionary) -> void:
	var team_id := int(team.get("id", -1))
	var current_money := int(team.get("money", 0))

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var information_row := HBoxContainer.new()
	information_row.custom_minimum_size = Vector2(0, 55)

	var name_label := Label.new()
	name_label.text = str(
		team.get("name", "Unnamed Team")
	)
	name_label.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)
	name_label.add_theme_font_override("font", BOARD_FONT)
	name_label.add_theme_font_size_override(
		"font_size",
		28
	)
	information_row.add_child(name_label)
	column.add_child(information_row)

	# Teams at $0 or below do not participate.
	if current_money <= 0:
		var unavailable_label := Label.new()
		unavailable_label.text = "Not eligible"
		unavailable_label.horizontal_alignment = (
			HORIZONTAL_ALIGNMENT_CENTER
		)

		column.add_child(unavailable_label)
		team_list.add_child(column)
		return

	required_team_ids.append(team_id)

	var scoring_row := HBoxContainer.new()
	scoring_row.custom_minimum_size = Vector2(0, 55)
	scoring_row.visible = false

	var incorrect_button := Button.new()
	incorrect_button.text = "Incorrect"
	incorrect_button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	var correct_button := Button.new()
	correct_button.text = "Correct"
	correct_button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	incorrect_button.pressed.connect(
		_score_final_answer.bind(
			team_id,
			false,
			correct_button,
			incorrect_button
		)
	)

	correct_button.pressed.connect(
		_score_final_answer.bind(
			team_id,
			true,
			correct_button,
			incorrect_button
		)
	)

	scoring_row.add_child(incorrect_button)
	scoring_row.add_child(correct_button)

	scoring_rows.append(scoring_row)
	column.add_child(scoring_row)
	team_list.add_child(column)


func _score_final_answer(
	team_id: int,
	correct: bool,
	correct_button: Button,
	incorrect_button: Button
) -> void:
	if judged_team_ids.has(team_id):
		return

	var team := GameInformation.get_team(team_id)

	if team.is_empty():
		return

	var wager := int(
		team.get("final_wager", 0)
	)
	var current_money := int(
		team.get("money", 0)
	)

	if correct:
		team["money"] = current_money + wager
		correct_button.text = "Correct ✓"
	else:
		team["money"] = current_money - wager
		incorrect_button.text = "Incorrect ✓"

	correct_button.disabled = true
	incorrect_button.disabled = true

	judged_team_ids[team_id] = true
	update_finish_button()


func _on_reveal_answer_button_pressed() -> void:
	if not answer_revealed:
		answer_revealed = true
		question_display.text = current_answer
		location_label.text = "Final Jeopardy Answer"

		for scoring_row in scoring_rows:
			scoring_row.show()

		reveal_button.text = "Finish Game"
		update_finish_button()
		return

	if all_teams_judged():
		get_tree().change_scene_to_file(END_SCENE)


func all_teams_judged() -> bool:
	for team_id in required_team_ids:
		if not judged_team_ids.has(team_id):
			return false

	return true


func update_finish_button() -> void:
	if not answer_revealed:
		return

	reveal_button.disabled = not all_teams_judged()
