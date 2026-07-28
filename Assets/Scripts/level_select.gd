#level_select.gd
extends Control

const GAME_SCENE := "res://Scenes/game.tscn"
const TEAM_MAKER_SCENE := "res://Scenes/team_maker.tscn"
const MENU_SCENE := "res://Scenes/menu.tscn"
const BOARD_FONT: Font = preload(
	"res://Assets/fonts/AGENCYFB-BOLD.TTF"
)

@onready var draft_list: VBoxContainer = %DraftList

@onready var back_button: Button = (
	$MarginContainer/HBoxContainer/BackButton
)

@onready var import_button: Button = (
	$MarginContainer2/DraftList/ImportLevelButton
)

var import_dialog: FileDialog


func _ready() -> void:
	back_button.pressed.connect(_go_back)
	import_button.pressed.connect(_show_import_dialog)

	create_import_dialog()
	refresh_level_list()


func create_import_dialog() -> void:
	import_dialog = FileDialog.new()
	import_dialog.title = "Import Jeopardy Level"
	import_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	import_dialog.access = FileDialog.ACCESS_FILESYSTEM
	import_dialog.filters = PackedStringArray([
		"*.json ; Jeopardy level files"
	])

	import_dialog.file_selected.connect(_import_level)
	add_child(import_dialog)


func refresh_level_list() -> void:
	# Remove generated level buttons, but keep ImportLevelButton.
	for child in draft_list.get_children():
		if child == import_button:
			continue

		draft_list.remove_child(child)
		child.queue_free()

	for path in LevelDraft.get_draft_paths():
		create_level_button(path)


func create_level_button(path: String) -> void:
	var level_button := Button.new()

	level_button.text = LevelDraft.get_draft_name(path)
	level_button.add_theme_font_size_override(
		"font_size",
		50
	)
	level_button.add_theme_font_override(
		"font",
		BOARD_FONT
	)
	level_button.tooltip_text = "Double-click to play"
	level_button.custom_minimum_size = Vector2(0, 70)
	level_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	level_button.gui_input.connect(
		_on_level_input.bind(path)
	)

	draft_list.add_child(level_button)

	# Keep ImportLevelButton at the bottom.
	draft_list.move_child(
		level_button,
		import_button.get_index()
	)


func _on_level_input(
	event: InputEvent,
	path: String
) -> void:
	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	if not event.pressed or not event.double_click:
		return

	open_level(path)


func open_level(path: String) -> void:
	if not LevelDraft.load_draft(path):
		push_warning("Could not load level: " + path)
		return
	GameInformation.reset_game()
	var result := get_tree().change_scene_to_file(
		TEAM_MAKER_SCENE
	)

	if result != OK:
		push_error(
			"Could not open Game scene: %s"
			% error_string(result)
		)


func _show_import_dialog() -> void:
	import_dialog.popup_centered_ratio(0.75)


func _import_level(source_path: String) -> void:
	var imported_path := LevelDraft.import_level(
		source_path
	)

	if imported_path.is_empty():
		push_warning(
			"That JSON file is not a valid Jeopardy level."
		)
		return

	refresh_level_list()


func _go_back() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)
