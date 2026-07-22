extends Node

const categories = 6
const questions = 5
const SAVE_PATH := "user://level_draft.json"

var selected_category := 0
var selected_question := 0

var category_names: Array = [
	"", "", "", "", "", ""
]

var clues: Array = []




func _ready() -> void:
	create_empty_clues()
	load_draft()


func create_empty_clues() -> void:
	clues.clear()
	for column in categories:
		var category_clues: Array = []
		for row in questions:
			category_clues.append({
				"question": "",
				"answer": "",
				"value": (row + 1) * 200
			})
		clues.append(category_clues)
	
func save_draft() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)

	if file == null:
		push_error("Could not save level draft.")
		return

	var data := {
		"categories": category_names,
		"clues": clues
	}
	file.store_string(JSON.stringify(data, "\t"))


func load_draft() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)

	if file == null:
		return

	var data = JSON.parse_string(file.get_as_text())

	if typeof(data) != TYPE_DICTIONARY:
		return

	category_names = data.get("categories", category_names)
	clues = data.get("clues", clues)
