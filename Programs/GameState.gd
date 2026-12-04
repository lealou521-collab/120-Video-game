extends Node

var player_name : String = "Y/N"
# Number of visits to each location
# Current line index in the story JSON arrary
var dialogue_index: int = 0
var dialogue_file: String = ""
# History of player choices (anchor names)
var choices_made: Array[String] = []
# Current location
var current_location: String = "UW_map"
# Tracks story progress
var story_progress: Dictionary = {
	"ARTS": 0,
	"ENV": 0,
	"ENG": 0,
	"MATH": 0,
	"HEALTH": 0,
	"SCI": 0
}

const DEFAULTS: Dictionary = {
	"dialogue_index": 0,
	"current_location": "UW_map",
	"dialogue_file": "",
	"player_name": "Y/N"
}

func reset() -> void:
	player_name = DEFAULTS["player_name"]
	dialogue_index = DEFAULTS["dialogue_index"]
	dialogue_file = ""
	choices_made = []
	current_location = DEFAULTS["current_location"]
	story_progress.clear()

func to_dict() -> Dictionary:
	return {
		"player_name": player_name,
		"save_version": 2,
		"dialogue_index": dialogue_index,
		"dialogue_file": dialogue_file,
		"current_location": current_location,
		"choices_made": choices_made.duplicate(),
		"story_progress": story_progress.duplicate(true),
		"timestamp": Time.get_datetime_string_from_system()
	}

func from_dict(data: Dictionary) -> void:
	player_name = data.get("player_name", DEFAULTS["player_name"])
	dialogue_index = data.get("dialogue_index", 0)
	dialogue_file = data.get("dialogue_file", "")
	choices_made.assign(data.get("choices_made", []))
	current_location = data.get("current_location", DEFAULTS["current_location"])
	story_progress = data.get("story_progress", {}).duplicate(true)

func get_story_index(story_name: String) -> int:
	return story_progress.get(story_name, 0)


func set_story_index(story_name: String, index: int) -> void:
	story_progress[story_name] = index
