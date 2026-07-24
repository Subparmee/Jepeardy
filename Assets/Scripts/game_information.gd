extends Node

var teams: Array = []
var finished_questions: Array = []

var next_team_id := 1


func _ready() -> void:
	reset_game()


func create_team() -> void:
	teams.append({
		"id": next_team_id,
		"name": "Team %d" % next_team_id,
		"money": 0
	})

	next_team_id += 1


func delete_team(team_id: int) -> void:
	for index in teams.size():
		var team: Dictionary = teams[index]

		if int(team.get("id", -1)) == team_id:
			teams.remove_at(index)
			return


func get_team(team_id: int) -> Dictionary:
	for team in teams:
		if int(team.get("id", -1)) == team_id:
			return team

	return {}


func reset_question_progress() -> void:
	finished_questions.clear()

	for column in LevelDraft.CATEGORIES:
		var column_questions: Array = []

		for row in LevelDraft.QUESTIONS:
			column_questions.append(false)

		finished_questions.append(column_questions)


func prepare_game() -> void:
	reset_question_progress()

	for team in teams:
		team["money"] = 0


func reset_game() -> void:
	teams.clear()
	next_team_id = 1
	reset_question_progress()


func mark_question_finished(
	column: int,
	row: int
) -> void:
	finished_questions[column][row] = true


func is_question_finished(
	column: int,
	row: int
) -> bool:
	return bool(finished_questions[column][row])
