# game_question.gd
extends Control

const GAME_SCENE := "res://Scenes/game.tscn"

const BOARD_FONT: Font = preload(
	"res://Assets/fonts/ARLRDBD.TTF"
)

@onready var team_list: VBoxContainer = %TeamList
@onready var question_display: RichTextLabel = %Question
@onready var reveal_button: Button = %RevealAnswerButton

@onready var location_label: Label = (
	$MarginContainer4/LocationLabel
)

var current_column := 0
var current_row := 0
var clue_value := 0

var current_question := ""
var current_answer := ""
var answer_revealed := false


func _ready() -> void:
	current_column = LevelDraft.selected_category
	current_row = LevelDraft.selected_question

	var clue: Dictionary = (
		LevelDraft.clues[current_column][current_row]
	)

	clue_value = int(
		clue.get("value", (current_row + 1) * 200)
	)
	current_question = str(
		clue.get("question", "")
	)
	current_answer = str(
		clue.get("answer", "")
	)

	var category_name := str(
		LevelDraft.category_names[current_column]
	)

	location_label.text = "%s — $%d" % [
		category_name,
		clue_value
	]
	question_display.add_theme_font_size_override("normal_font_size", 80)

	question_display.text = current_question
	print(current_question.length())
	if current_question.length() > 400:
		question_display.add_theme_font_size_override("normal_font_size", 60)
		question_display.text = current_question
	reveal_button.text = "Reveal Answer"

	refresh_team_list()


func refresh_team_list() -> void:
	for child in team_list.get_children():
		team_list.remove_child(child)
		child.queue_free()

	for team in GameInformation.teams:
		create_team_display(team)


func create_team_display(team: Dictionary) -> void:
	var team_id := int(team.get("id", -1))

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var information_row := HBoxContainer.new()
	information_row.custom_minimum_size = Vector2(0, 55)

	var money_button_row := HBoxContainer.new()
	money_button_row.custom_minimum_size = Vector2(0, 55)

	var name_label := Label.new()
	name_label.text = str(
		team.get("name", "Unnamed Team")
	)
	name_label.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)
	name_label.add_theme_font_override(
		"font",
		BOARD_FONT
	)
	name_label.add_theme_font_size_override(
		"font_size",
		28
	)

	var money_label := Label.new()
	money_label.text = "$%d" % int(
		team.get("money", 0)
	)
	money_label.custom_minimum_size = Vector2(160, 0)
	money_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_RIGHT
	)
	money_label.add_theme_font_override(
		"font",
		BOARD_FONT
	)
	money_label.add_theme_font_size_override(
		"font_size",
		28
	)
	money_label.add_theme_color_override(
		"font_color",
		Color("#FFDE21")
	)

	var remove_money_button := Button.new()
	remove_money_button.text = "-$%d" % clue_value
	remove_money_button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	var add_money_button := Button.new()
	add_money_button.text = "+$%d" % clue_value
	add_money_button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	remove_money_button.pressed.connect(
		_change_team_money.bind(
			team_id,
			-clue_value,
			money_label
		)
	)

	add_money_button.pressed.connect(
		_change_team_money.bind(
			team_id,
			clue_value,
			money_label
		)
	)

	information_row.add_child(name_label)
	information_row.add_child(money_label)

	money_button_row.add_child(remove_money_button)
	money_button_row.add_child(add_money_button)

	column.add_child(information_row)
	column.add_child(money_button_row)

	team_list.add_child(column)


func _change_team_money(
	team_id: int,
	amount: int,
	money_label: Label
) -> void:
	var team := GameInformation.get_team(team_id)

	if team.is_empty():
		return

	team["money"] = int(
		team.get("money", 0)
	) + amount

	money_label.text = "$%d" % int(team["money"])


func _on_reveal_answer_button_pressed() -> void:
	if not answer_revealed:
		answer_revealed = true
		question_display.text = current_answer
		reveal_button.text = "Return to Board"

		GameInformation.mark_question_finished(
			current_column,
			current_row
		)
	else:
		get_tree().change_scene_to_file(GAME_SCENE)
