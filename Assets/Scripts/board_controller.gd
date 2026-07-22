extends Control

const categories := 6
const questions := 5

@onready var board: GridContainer = %Board
const BOARD_FONT: Font = preload(
	"res://Assets/fonts/ARLRDBD.TTF"
)

func _ready() -> void:
	create_board()

func create_board() -> void:
	board.columns = categories
	board.add_theme_constant_override("h_separation", 0)
	board.add_theme_constant_override("v_separation", 0)
	for column in categories:
		var category_input := LineEdit.new()
		
		category_input.text = str(LevelDraft.category_names[column])
		category_input.text_changed.connect(
			_on_category_changed.bind(column)
		)

		category_input.placeholder_text = "Category %d" % (column + 1)
		category_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
		category_input.custom_minimum_size = Vector2(220, 80)
		category_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		category_input.add_theme_stylebox_override(
			"normal",
			create_cell_style()
		)
		category_input.add_theme_stylebox_override(
			"focus",
			create_cell_style(Color(1, 1, 1, 0.2))
		)

		category_input.add_theme_font_override("font", BOARD_FONT)
		category_input.add_theme_font_size_override("font_size", 60)

		category_input.add_theme_color_override(
			"font_color",
			Color.WHITE
		)
		category_input.add_theme_color_override(
			"font_placeholder_color",
			Color(1, 1, 1, 0.6)
		)

		board.add_child(category_input)
	
	for row in questions:
		for column in categories:
			var value := (row + 1) * 200
			var question_index := row * categories + column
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
			button.add_theme_font_override("font", BOARD_FONT)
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
			button.add_theme_font_size_override("font_size", 60)

			button.pressed.connect(
				_on_question_pressed.bind(column, row, value)
			)

			board.add_child(button)
			var clue: Dictionary = LevelDraft.clues[column][row]

			if not str(clue["question"]).is_empty():
				button.text = "$%d ✓" % value
			else:
				button.text = "$%d" % value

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


func _on_category_changed(
	new_text: String,
	column: int
) -> void:
	LevelDraft.category_names[column] = new_text
