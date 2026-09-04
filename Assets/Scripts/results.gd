# results.gd
extends Control

const MENU_SCENE := "res://Scenes/menu.tscn"

const BOARD_FONT: Font = preload(
	"res://Assets/fonts/ARLRDBD.TTF"
)

@onready var team_list: VBoxContainer = %TeamList
@onready var back_button: Button = %BackButton


func _ready() -> void:
	create_results()

	# Remove this connection if BackButton is already
	# connected through the Inspector.
	if not back_button.pressed.is_connected(
		_on_back_button_pressed
	):
		back_button.pressed.connect(
			_on_back_button_pressed
		)


func create_results() -> void:
	for child in team_list.get_children():
		team_list.remove_child(child)
		child.queue_free()

	if GameInformation.teams.is_empty():
		create_no_teams_message()
		return

	var sorted_teams: Array = (
		GameInformation.teams.duplicate()
	)

	sorted_teams.sort_custom(
		func(first: Dictionary, second: Dictionary) -> bool:
			return int(first.get("money", 0)) > int(
				second.get("money", 0)
			)
	)

	create_winner_heading(sorted_teams)

	var previous_score := 0
	var displayed_rank := 0

	for index in sorted_teams.size():
		var team: Dictionary = sorted_teams[index]
		var score := int(team.get("money", 0))

		if index == 0 or score != previous_score:
			displayed_rank = index + 1

		create_team_result(
			team,
			displayed_rank,
			index == 0
		)

		previous_score = score


func create_winner_heading(
	sorted_teams: Array
) -> void:
	var highest_score := int(
		sorted_teams[0].get("money", 0)
	)
	var winner_names: Array[String] = []

	for team in sorted_teams:
		var score := int(team.get("money", 0))

		if score != highest_score:
			break

		winner_names.append(
			str(team.get("name", "Unnamed Team"))
		)

	var heading := Label.new()
	heading.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)
	heading.custom_minimum_size = Vector2(0, 100)
	heading.add_theme_font_override("font", BOARD_FONT)
	heading.add_theme_font_size_override(
		"font_size",
		42
	)
	heading.add_theme_color_override(
		"font_color",
		Color("#FFDE21")
	)

	if winner_names.size() == 1:
		heading.text = (
			"Winner: " + winner_names[0]
		)
	else:
		heading.text = (
			"Tie: " + " & ".join(winner_names)
		)

	team_list.add_child(heading)


func create_team_result(
	team: Dictionary,
	rank: int,
	is_top_team: bool
) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(700, 70)

	var rank_label := Label.new()
	rank_label.text = "#%d" % rank
	rank_label.custom_minimum_size = Vector2(90, 0)
	rank_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	var name_label := Label.new()
	name_label.text = str(
		team.get("name", "Unnamed Team")
	)
	name_label.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	var score := int(team.get("money", 0))

	var score_label := Label.new()
	score_label.text = format_money(score)
	score_label.custom_minimum_size = Vector2(180, 0)
	score_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_RIGHT
	)

	for label in [
		rank_label,
		name_label,
		score_label
	]:
		label.add_theme_font_override(
			"font",
			BOARD_FONT
		)
		label.add_theme_font_size_override(
			"font_size",
			32
		)

	if is_top_team:
		rank_label.add_theme_color_override(
			"font_color",
			Color("#FFDE21")
		)
		name_label.add_theme_color_override(
			"font_color",
			Color("#FFDE21")
		)
		score_label.add_theme_color_override(
			"font_color",
			Color("#FFDE21")
		)

	row.add_child(rank_label)
	row.add_child(name_label)
	row.add_child(score_label)

	team_list.add_child(row)


func create_no_teams_message() -> void:
	var message := Label.new()
	message.text = "No team results available."
	message.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)
	message.add_theme_font_override("font", BOARD_FONT)
	message.add_theme_font_size_override(
		"font_size",
		32
	)

	team_list.add_child(message)


func format_money(amount: int) -> String:
	if amount < 0:
		return "-$%d" % abs(amount)

	return "$%d" % amount


func _on_back_button_pressed() -> void:
	GameInformation.reset_game()

	get_tree().change_scene_to_file(
		MENU_SCENE
	)
