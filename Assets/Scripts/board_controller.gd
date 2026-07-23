#board_controller.gd
extends Control

const categories := 6
const questions := 5

@onready var board: GridContainer = %Board
@onready var final_jeopardy_button: Button = %FinalJeopardyButton
@onready var title: LineEdit = %Title
const BOARD_FONT: Font = preload(
	"res://Assets/fonts/ARLRDBD.TTF"
)

func _ready() -> void:
	create_board()
	update_final_button()
	if !str(LevelDraft.level_name).is_empty():
		title.text = LevelDraft.level_name

func update_final_button() -> void:
	var final := LevelDraft.final_jeopardy

	var topic_complete := not str(
		final.get("topic", "")
	).strip_edges().is_empty()

	var question_complete := not str(
		final.get("question", "")
	).strip_edges().is_empty()

	var answer_complete := not str(
		final.get("answer", "")
	).strip_edges().is_empty()

	if topic_complete and question_complete and answer_complete:
		final_jeopardy_button.text = "Final Jeopardy ✓"
	else:
		final_jeopardy_button.text = "Final Jeopardy"

func create_board() -> void:
	board.columns = categories
	board.add_theme_constant_override("h_separation", 0)
	board.add_theme_constant_override("v_separation", 0)

	# Create the six category buttons.
	for column in categories:
		var category_button := Button.new()
		var category_name := str(
			LevelDraft.category_names[column]
		)

		if category_name.strip_edges().is_empty():
			category_name = "Category %d" % (column + 1)

		category_button.name = "Category%d" % (column + 1)
		category_button.text = category_name
		category_button.custom_minimum_size = Vector2(220, 150)
		category_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		category_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		category_button.autowrap_mode = (
			TextServer.AUTOWRAP_WORD_SMART
		)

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
		category_button.add_theme_color_override(
			"font_hover_color",
			Color("#FFDE21")
		)
		category_button.add_theme_color_override(
			"font_pressed_color",
			Color("#D4AF37")
		)
		category_button.add_theme_color_override(
			"font_focus_color",
			Color.WHITE
		)

		resize_category_button(category_button)

		category_button.pressed.connect(
			_on_category_pressed.bind(column)
		)

		board.add_child(category_button)

	# Create the five rows of question buttons.
	for row in questions:
		for column in categories:
			var value := (row + 1) * 200
			var question_index := (
				row * categories + column
			)
			var clue: Dictionary = (
				LevelDraft.clues[column][row]
			)

			var button := Button.new()

			button.name = "Question%d" % question_index
			button.text = "$%d" % value
			button.custom_minimum_size = Vector2(220, 110)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.size_flags_vertical = Control.SIZE_EXPAND_FILL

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
				Color("#F4D35E")
			)

			if not str(clue["question"]).is_empty():
				button.text = "$%d ✓" % value

			button.pressed.connect(
				_on_question_pressed.bind(
					column,
					row,
					value
				)
			)

			board.add_child(button)
			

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

	style.corner_radius_top_left = 0
	style.corner_radius_top_right = 0
	style.corner_radius_bottom_left = 0
	style.corner_radius_bottom_right = 0

	return style


func _on_question_pressed(
	column: int,
	row: int,
	value: int
) -> void:
	LevelDraft.selected_category = column
	LevelDraft.selected_question = row
	LevelDraft.save_draft()

	get_tree().change_scene_to_file(
		"res://Scenes/question_editor.tscn"
	)

func _on_category_pressed(column: int) -> void:
	LevelDraft.selected_category = column
	LevelDraft.save_draft()

	get_tree().change_scene_to_file(
		"res://Scenes/category_editor.tscn"
	)
	
func resize_category_button(button: Button) -> void:
	var length := button.text.length()
	var font_size := 60

	if length > 10:
		font_size = 50
	if length > 18:
		font_size = 42
	if length > 28:
		font_size = 34
	if length > 40:
		font_size = 26

	button.add_theme_font_size_override(
		"font_size",
		font_size
	)
	
	
func _on_back_button_pressed() -> void:
	LevelDraft.save_draft()

	get_tree().change_scene_to_file(
		"res://Scenes/create_level.tscn"
	)


func _on_title_text_changed(new_text: String) -> void:
	LevelDraft.level_name = new_text


func _on_final_jeopardy_button_pressed() -> void:
	LevelDraft.save_draft()

	get_tree().change_scene_to_file(
		"res://Scenes/final_editor.tscn"
	)
