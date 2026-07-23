# level_draft.gd
extends Node

const CATEGORIES := 6
const QUESTIONS := 5
const DRAFT_DIRECTORY := "user://level_drafts"

var selected_category := 0
var selected_question := 0

var current_draft_path := ""
var level_id := ""
var level_name := ""

var category_names: Array = []
var clues: Array = []

var final_jeopardy: Dictionary = {}


func _ready() -> void:
	_create_draft_directory()
	reset_draft()


func _create_draft_directory() -> void:
	var user_directory := DirAccess.open("user://")

	if user_directory == null:
		push_error("Could not open the user directory.")
		return

	if not user_directory.dir_exists("level_drafts"):
		var result := user_directory.make_dir("level_drafts")

		if result != OK:
			push_error("Could not create the draft directory.")


func reset_draft() -> void:
	selected_category = 0
	selected_question = 0

	current_draft_path = ""
	level_id = ""
	level_name = ""

	category_names = []

	for column in CATEGORIES:
		category_names.append("")

	final_jeopardy = {
		"topic": "",
		"question": "",
		"answer": ""
	}

	create_empty_clues()


func create_empty_clues() -> void:
	clues.clear()

	for column in CATEGORIES:
		var category_clues: Array = []

		for row in QUESTIONS:
			category_clues.append({
				"question": "",
				"answer": "",
				"value": (row + 1) * 200
			})

		clues.append(category_clues)


func generate_unique_level_id() -> String:
	while true:
		var candidate := "%d_%d" % [
			int(Time.get_unix_time_from_system()),
			randi()
		]

		var candidate_path := DRAFT_DIRECTORY.path_join(
			"level_%s.json" % candidate
		)

		if not FileAccess.file_exists(candidate_path):
			return candidate

	return ""


func create_new_draft() -> void:
	reset_draft()

	level_id = generate_unique_level_id()
	level_name = ""

	current_draft_path = DRAFT_DIRECTORY.path_join(
		"level_%s.json" % level_id
	)

	save_draft()


func save_draft() -> void:
	if current_draft_path.is_empty():
		create_new_draft()
		return

	var file := FileAccess.open(
		current_draft_path,
		FileAccess.WRITE
	)

	if file == null:
		push_error(
			"Could not save draft: " + current_draft_path
		)
		return

	var data := {
		"level_id": level_id,
		"level_name": level_name,
		"categories": category_names,
		"clues": clues,
		"final_jeopardy": final_jeopardy
	}

	file.store_string(JSON.stringify(data, "\t"))


func load_draft(path: String) -> bool:
	var file := FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_warning("Could not open draft: " + path)
		return false

	var data = JSON.parse_string(file.get_as_text())

	if typeof(data) != TYPE_DICTIONARY:
		push_warning("Draft is not valid JSON: " + path)
		return false

	var loaded_categories = data.get("categories", [])
	var loaded_clues = data.get("clues", [])

	if typeof(loaded_categories) != TYPE_ARRAY:
		return false

	if typeof(loaded_clues) != TYPE_ARRAY:
		return false

	if loaded_categories.size() != CATEGORIES:
		return false

	if loaded_clues.size() != CATEGORIES:
		return false

	for category_clues in loaded_clues:
		if typeof(category_clues) != TYPE_ARRAY:
			return false

		if category_clues.size() != QUESTIONS:
			return false

	current_draft_path = path

	level_id = str(
		data.get(
			"level_id",
			path.get_file().get_basename()
		)
	)

	level_name = str(
		data.get("level_name", "")
	)

	category_names = loaded_categories
	clues = loaded_clues

	var loaded_final = data.get("final_jeopardy", {})

	if typeof(loaded_final) == TYPE_DICTIONARY:
		final_jeopardy = {
			"topic": str(
				loaded_final.get("topic", "")
			),
			"question": str(
				loaded_final.get("question", "")
			),
			"answer": str(
				loaded_final.get("answer", "")
			)
		}
	else:
		final_jeopardy = {
			"topic": "",
			"question": "",
			"answer": ""
		}

	selected_category = 0
	selected_question = 0

	return true

func import_level(source_path: String) -> String:
	if not load_draft(source_path):
		return ""

	level_id = generate_unique_level_id()

	current_draft_path = DRAFT_DIRECTORY.path_join(
		"level_%s.json" % level_id
	)

	save_draft()
	return current_draft_path


func get_draft_paths() -> Array[String]:
	var paths: Array[String] = []

	for file_name in DirAccess.get_files_at(
		DRAFT_DIRECTORY
	):
		if file_name.get_extension().to_lower() != "json":
			continue

		paths.append(
			DRAFT_DIRECTORY.path_join(file_name)
		)

	paths.sort()
	return paths


func get_draft_name(path: String) -> String:
	var file := FileAccess.open(path, FileAccess.READ)

	if file == null:
		return path.get_file().get_basename()

	var data = JSON.parse_string(file.get_as_text())

	if typeof(data) != TYPE_DICTIONARY:
		return path.get_file().get_basename()

	var saved_name := str(
		data.get("level_name", "")
	).strip_edges()

	var saved_id := str(
		data.get(
			"level_id",
			path.get_file().get_basename()
		)
	)

	if saved_name.is_empty():
		return "Untitled Level — " + saved_id

	return saved_name


func delete_draft(path: String) -> bool:
	var absolute_path := ProjectSettings.globalize_path(
		path
	)
	var result := DirAccess.remove_absolute(
		absolute_path
	)

	if result != OK:
		push_warning("Could not delete draft: " + path)
		return false

	if current_draft_path == path:
		reset_draft()

	return true


func is_final_jeopardy_complete() -> bool:
	var topic := str(
		final_jeopardy.get("topic", "")
	).strip_edges()

	var question := str(
		final_jeopardy.get("question", "")
	).strip_edges()

	var answer := str(
		final_jeopardy.get("answer", "")
	).strip_edges()

	return (
		not topic.is_empty()
		and not question.is_empty()
		and not answer.is_empty()
	)
