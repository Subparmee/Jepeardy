#creat_level.gd
extends Control

const EDITOR_SCENE := "res://Scenes/game_creator.tscn"
const MENU_SCENE := "res://Scenes/menu.tscn"

@onready var draft_list: VBoxContainer = %DraftList
@onready var back_button: Button = %BackButton
@onready var create_button: Button = %CreateEmptyButton


func _ready() -> void:
	back_button.pressed.connect(_go_to_menu)
	create_button.pressed.connect(_create_empty_level)

	refresh_draft_list()


func refresh_draft_list() -> void:
	# Remove the old list.
	for child in draft_list.get_children():
		draft_list.remove_child(child)
		child.queue_free()

	# Add every saved draft.
	for path in LevelDraft.get_draft_paths():
		create_draft_row(path)


func create_draft_row(path: String) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 70)

	var open_button := Button.new()
	open_button.text = LevelDraft.get_draft_name(path)
	open_button.tooltip_text = "Double-click to edit"
	open_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var delete_button := Button.new()
	delete_button.text = "Delete"
	delete_button.tooltip_text = "Double-click to permanently delete"
	delete_button.custom_minimum_size = Vector2(160, 0)

	open_button.gui_input.connect(
		_on_draft_input.bind(path)
	)
	delete_button.gui_input.connect(
		_on_delete_input.bind(path)
	)

	row.add_child(open_button)
	row.add_child(delete_button)
	draft_list.add_child(row)


func _on_draft_input(
	event: InputEvent,
	path: String
) -> void:
	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	if not event.pressed or not event.double_click:
		return

	if LevelDraft.load_draft(path):
		get_tree().change_scene_to_file(EDITOR_SCENE)
	else:
		push_warning("Could not load draft: " + path)


func _on_delete_input(
	event: InputEvent,
	path: String
) -> void:
	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	if not event.pressed or not event.double_click:
		return

	if LevelDraft.delete_draft(path):
		refresh_draft_list()
	else:
		push_warning("Could not delete draft: " + path)


func _create_empty_level() -> void:
	LevelDraft.create_new_draft()
	get_tree().change_scene_to_file(EDITOR_SCENE)


func _go_to_menu() -> void:
	get_tree().change_scene_to_file(MENU_SCENE)
