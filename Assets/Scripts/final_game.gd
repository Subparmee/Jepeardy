# final_game.gd
extends Control

const QUESTION_SCENE := "res://Scenes/final_question.tscn"

const BOARD_FONT: Font = preload(
	"res://Assets/fonts/ARLRDBD.TTF"
)

@onready var team_list: VBoxContainer = %TeamList
@onready var topic_display: RichTextLabel = %Topic
@onready var bets_button: Button = %BetsButton
@onready var location_label: Label = %LocationLabel
@onready var bets_window: Window = %BetsWindow

var wager_list: VBoxContainer
var wager_message: Label
var wager_inputs: Dictionary = {}

var bets_placed := false


func _ready() -> void:
	bets_window.hide()
	var topic := str(
		LevelDraft.final_jeopardy.get("topic", "")
	)

	location_label.text = "FINAL JEOPARDY TOPIC"
	topic_display.text = topic

	bets_placed = false
	bets_button.text = "Enter Wagers"

	create_bets_window()
	refresh_team_list()


func create_bets_window() -> void:
	bets_window.title = "Secret Final Jeopardy Wagers"
	bets_window.size = Vector2i(700, 500)
	bets_window.exclusive = true
	bets_window.close_requested.connect(bets_window.hide)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	margin.add_theme_constant_override(
		"margin_left",
		24
	)
	margin.add_theme_constant_override(
		"margin_right",
		24
	)
	margin.add_theme_constant_override(
		"margin_top",
		24
	)
	margin.add_theme_constant_override(
		"margin_bottom",
		24
	)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var heading := Label.new()
	heading.text = "Enter Wagers"
	heading.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)
	heading.add_theme_font_override("font", BOARD_FONT)
	heading.add_theme_font_size_override("font_size", 28)

	wager_message = Label.new()
	wager_message.horizontal_alignment = (
		HORIZONTAL_ALIGNMENT_CENTER
	)
	wager_message.add_theme_color_override(
		"font_color",
		Color("#FFDE21")
	)

	wager_list = VBoxContainer.new()
	wager_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wager_list.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var confirm_button := Button.new()
	confirm_button.text = "Lock All Wagers"
	confirm_button.custom_minimum_size = Vector2(0, 60)
	confirm_button.pressed.connect(_lock_all_wagers)

	content.add_child(heading)
	content.add_child(wager_message)
	content.add_child(wager_list)
	content.add_child(confirm_button)

	margin.add_child(content)
	bets_window.add_child(margin)


func refresh_team_list() -> void:
	for child in team_list.get_children():
		team_list.remove_child(child)
		child.queue_free()

	for team in GameInformation.teams:
		create_team_display(team)


func create_team_display(team: Dictionary) -> void:
	var information_row := HBoxContainer.new()
	information_row.custom_minimum_size = Vector2(0, 55)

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

	information_row.add_child(name_label)
	information_row.add_child(money_label)

	team_list.add_child(information_row)


func refresh_wager_inputs() -> void:
	wager_inputs.clear()
	wager_message.text = ""

	for child in wager_list.get_children():
		wager_list.remove_child(child)
		child.queue_free()

	for team in GameInformation.teams:
		create_wager_input(team)


func create_wager_input(team: Dictionary) -> void:
	var team_id := int(team.get("id", -1))
	var team_name := str(team.get("name", "Team"))
	var maximum_wager := maxi(
		int(team.get("money", 0)),
		0
	)

	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 55)

	var name_label := Label.new()
	name_label.text = team_name
	name_label.size_flags_horizontal = (
		Control.SIZE_EXPAND_FILL
	)

	row.add_child(name_label)

	if maximum_wager == 0:
		var unavailable_label := Label.new()
		unavailable_label.text = "Not eligible"

		team["final_wager"] = 0
		team["wager_locked"] = true

		row.add_child(unavailable_label)
		wager_list.add_child(row)
		return

	var wager_input := LineEdit.new()
	wager_input.placeholder_text = (
		"$0 to $%d" % maximum_wager
	)

	# The wager displays as dots while being entered.
	wager_input.secret = true
	wager_input.secret_character = "●"
	wager_input.custom_minimum_size = Vector2(220, 0)

	wager_inputs[team_id] = wager_input

	row.add_child(wager_input)
	wager_list.add_child(row)


func _lock_all_wagers() -> void:
	var pending_wagers: Dictionary = {}

	for team in GameInformation.teams:
		var team_id := int(team.get("id", -1))
		var team_name := str(team.get("name", "Team"))
		var maximum_wager := maxi(
			int(team.get("money", 0)),
			0
		)

		if maximum_wager == 0:
			pending_wagers[team_id] = 0
			continue

		var wager_input := (
			wager_inputs.get(team_id) as LineEdit
		)

		if wager_input == null:
			wager_message.text = (
				"Missing wager for " + team_name
			)
			return

		var entered_text := wager_input.text.strip_edges()

		if not entered_text.is_valid_int():
			wager_message.text = (
				"Enter a whole-number wager for "
				+ team_name
			)
			return

		var wager := int(entered_text)

		if wager < 0 or wager > maximum_wager:
			wager_message.text = (
				"%s must wager between $0 and $%d."
				% [team_name, maximum_wager]
			)
			return

		pending_wagers[team_id] = wager

	for team in GameInformation.teams:
		var team_id := int(team.get("id", -1))

		team["final_wager"] = int(
			pending_wagers.get(team_id, 0)
		)
		team["wager_locked"] = true

	for input in wager_inputs.values():
		var wager_input := input as LineEdit

		if wager_input != null:
			wager_input.clear()

	bets_placed = true
	bets_button.text = "Go to Question"
	bets_window.hide()


func _on_bets_button_pressed() -> void:
	if not bets_placed:
		refresh_wager_inputs()
		bets_window.popup_centered()
		return

	get_tree().change_scene_to_file(QUESTION_SCENE)
