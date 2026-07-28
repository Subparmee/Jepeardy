# game_board_controller.gd
extends Control

const CATEGORIES := 6
const QUESTIONS := 5

const QUESTION_SCENE := "res://Scenes/game_question.tscn"
const FINAL_SCENE := "res://Scenes/final_game.tscn"

const BOARD_FONT: Font = preload(
	"res://Assets/fonts/ARLRDBD.TTF"
)

@onready var board: GridContainer = %Board
@onready var title: Label = %Title
@onready var final_button: Button = %FinalJeopardyButton
@onready var team_list: VBoxContainer = %TeamList


func _ready() -> void:
	title.text = LevelDraft.level_name

	if title.text.strip_edges().is_empty():
		title.text = "Untitled Level"

	final_button.pressed.connect(_open_final_jeopardy)

	create_board()
	preserve_final_button_appearance()
	refresh_team_list()
	update_final_button()


func create_board() -> void:
	board.columns = CATEGORIES
	board.add_theme_constant_override("h_separation", 0)
	board.add_theme_constant_override("v_separation", 0)

	create_category_headers()
	create_question_buttons()


func create_category_headers() -> void:
	for column in CATEGORIES:
		var category_button := Button.new()
		var category_name := str(
			LevelDraft.category_names[column]
		)

		if category_name.strip_edges().is_empty():
			category_name = "Category %d" % (column + 1)

		category_button.text = category_name
		category_button.custom_minimum_size = Vector2(220, 150)
		category_button.size_flags_horizontal = (
			Control.SIZE_EXPAND_FILL
		)
		category_button.alignment = (
			HORIZONTAL_ALIGNMENT_CENTER
		)
		category_button.autowrap_mode = (
			TextServer.AUTOWRAP_WORD_SMART
		)
		category_button.focus_mode = Control.FOCUS_NONE
		category_button.mouse_filter = Control.MOUSE_FILTER_IGNORE

		for state in [
			"normal",
			"hover",
			"pressed",
			"focus",
			"disabled"
		]:
			category_button.add_theme_stylebox_override(
				state,
				create_cell_style()
			)

		category_button.add_theme_font_override(
			"font",
			BOARD_FONT
		)
		category_button.add_theme_color_override(
			"font_color",
			Color.WHITE
		)
		category_button.add_theme_font_size_override(
			"font_size",
			category_font_size(category_name)
		)

		board.add_child(category_button)


func create_question_buttons() -> void:
	for row in QUESTIONS:
		for column in CATEGORIES:
			var clue: Dictionary = (
				LevelDraft.clues[column][row]
			)
			var value := int(
				clue.get("value", (row + 1) * 200)
			)

			var button := Button.new()

			button.name = "Question_%d_%d" % [
				column,
				row
			]
			button.custom_minimum_size = Vector2(220, 110)
			button.size_flags_horizontal = (
				Control.SIZE_EXPAND_FILL
			)
			button.size_flags_vertical = (
				Control.SIZE_EXPAND_FILL
			)

			style_question_button(button)

			var finished := (
				GameInformation.is_question_finished(
					column,
					row
				)
			)

			if finished:
				button.text = ""
				button.disabled = true
			else:
				button.text = "$%d" % value
				button.pressed.connect(
					_open_question.bind(column, row)
				)

			board.add_child(button)


func style_question_button(button: Button) -> void:
	for state in [
		"normal",
		"hover",
		"pressed",
		"focus",
		"disabled"
	]:
		button.add_theme_stylebox_override(
			state,
			create_cell_style()
		)

	button.add_theme_font_override(
		"font",
		BOARD_FONT
	)
	button.add_theme_font_size_override(
		"font_size",
		60
	)

	button.add_theme_color_override(
		"font_color",
		Color("#FFDE21")
	)
	button.add_theme_color_override(
		"font_hover_color",
		Color.WHITE
	)
	button.add_theme_color_override(
		"font_pressed_color",
		Color("#D4AF37")
	)
	button.add_theme_color_override(
		"font_focus_color",
		Color("#FFDE21")
	)
	button.add_theme_color_override(
		"font_disabled_color",
		Color.TRANSPARENT
	)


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
	remove_money_button.text = "-$200"
	remove_money_button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	var add_money_button := Button.new()
	add_money_button.text = "+$200"
	add_money_button.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	remove_money_button.pressed.connect(
		_change_team_money.bind(team_id,-200,money_label)
	)

	add_money_button.pressed.connect(
		_change_team_money.bind(team_id,200,money_label)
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

func create_cell_style(
	background_color: Color = Color.TRANSPARENT
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()

	style.bg_color = background_color
	style.border_color = Color.BLACK

	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1

	return style


func category_font_size(category_name: String) -> int:
	var length := category_name.length()

	if length > 40:
		return 10
	if length > 28:
		return 18
	if length > 18:
		return 26
	if length > 10:
		return 34

	return 42


func _open_question(
	column: int,
	row: int
) -> void:
	LevelDraft.selected_category = column
	LevelDraft.selected_question = row

	var result := get_tree().change_scene_to_file(
		QUESTION_SCENE
	)

	if result != OK:
		push_error(
			"Could not open question scene: %s"
			% error_string(result)
		)


func all_questions_finished() -> bool:
	for column in CATEGORIES:
		for row in QUESTIONS:
			if not GameInformation.is_question_finished(
				column,
				row
			):
				return false

	return true


func update_final_button() -> void:
	var board_finished := all_questions_finished()
	var final_complete := (
		LevelDraft.is_final_jeopardy_complete()
	)

	#final_button.disabled = (
	#	not board_finished or not final_complete
	#)
	
func preserve_final_button_appearance() -> void:
	final_button.add_theme_stylebox_override(
		"disabled",
		final_button.get_theme_stylebox("normal")
	)

	final_button.add_theme_color_override(
		"font_disabled_color",
		final_button.get_theme_color("font_color")
	)

	final_button.add_theme_color_override(
		"icon_disabled_color",
		final_button.get_theme_color("icon_normal_color")
	)


func _open_final_jeopardy() -> void:
	#if final_button.disabled:
	#	return

	get_tree().change_scene_to_file(FINAL_SCENE)
