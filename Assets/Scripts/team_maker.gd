extends Control

const LEVEL_SELECT_SCENE := "res://Scenes/level_select.tscn"
const GAME_SCENE := "res://Scenes/game.tscn"

@onready var team_list: VBoxContainer = %DraftList
@onready var back_button: Button = %BackButton
@onready var add_team_button: Button = %AddTeamButton
@onready var start_game_button: Button = %StartGameButton


func _ready() -> void:
	back_button.pressed.connect(_go_back)
	add_team_button.pressed.connect(_add_team)
	start_game_button.pressed.connect(_start_game)

	refresh_team_list()


func refresh_team_list() -> void:
	# Remove generated team rows but keep AddTeamButton.
	for child in team_list.get_children():
		if child == add_team_button:
			continue

		team_list.remove_child(child)
		child.queue_free()

	for team in GameInformation.teams:
		create_team_row(team)

	update_start_button()


func create_team_row(team: Dictionary) -> void:
	var team_id := int(team.get("id", -1))

	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 70)

	var name_input := LineEdit.new()
	name_input.text = str(team.get("name", ""))
	name_input.placeholder_text = "Team name"
	name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var money_label := Label.new()
	money_label.text = "$%d" % int(
		team.get("money", 0)
	)
	money_label.custom_minimum_size = Vector2(120, 0)
	money_label.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)

	var delete_button := Button.new()
	delete_button.text = "Delete"
	delete_button.custom_minimum_size = Vector2(160, 0)

	name_input.text_changed.connect(
		_on_team_name_changed.bind(team_id)
	)
	delete_button.pressed.connect(
		_on_delete_team.bind(team_id)
	)

	row.add_child(name_input)
	row.add_child(money_label)
	row.add_child(delete_button)

	team_list.add_child(row)

	# Keep AddTeamButton below all generated rows.
	team_list.move_child(
		row,
		add_team_button.get_index()
	)


func _add_team() -> void:
	GameInformation.create_team()
	refresh_team_list()


func _on_team_name_changed(
	new_name: String,
	team_id: int
) -> void:
	var team: Dictionary = GameInformation.get_team(team_id)

	if team.is_empty():
		return

	team["name"] = new_name.strip_edges()
	update_start_button()


func _on_delete_team(team_id: int) -> void:
	GameInformation.delete_team(team_id)
	refresh_team_list()


func update_start_button() -> void:
	if GameInformation.teams.is_empty():
		start_game_button.disabled = true
		return

	for team in GameInformation.teams:
		var team_name := str(
			team.get("name", "")
		).strip_edges()

		if team_name.is_empty():
			start_game_button.disabled = true
			return

	start_game_button.disabled = false


func _start_game() -> void:
	if start_game_button.disabled:
		return

	GameInformation.prepare_game()
	get_tree().change_scene_to_file(GAME_SCENE)


func _go_back() -> void:
	get_tree().change_scene_to_file(
		LEVEL_SELECT_SCENE
	)
