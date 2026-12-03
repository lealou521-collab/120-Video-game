extends Node

var player_name : String = "Y/N"
# Number of visits to each location
var visit_number : int = 0
# Current line index in the story JSON arrary
var dialogue_index: int = 0
# History of player choices (anchor names)
var choices_made: Array[String] = []
# Affection level with each character
var affection_meter: int = 0
# Current location
var current_location: String = "UW_map"

const DEFAULTS: Dictionary = {
	"visit_number": 0,
	"dialogue_index": 0,
	"affection_meter": 0,
	"current_location": "UW_map",
	"player_name": "Y/N"
}

func reset() -> void:
	player_name = DEFAULTS["player_name"]
	visit_number = DEFAULTS["visit_number"]
	dialogue_index = DEFAULTS["dialogue_index"]
	choices_made = []
	affection_meter = DEFAULTS["affection_meter"]
	current_location = DEFAULTS["current_location"]

func to_dict() -> Dictionary:
	return {
		"player_name": player_name,
		"save_version": 1,
		"visit_number": visit_number,
		"dialogue_index": dialogue_index,
		"affection_meter": affection_meter,
		"current_location": current_location,
		"choices_made": choices_made.duplicate()
	}

func from_dict(data: Dictionary) -> void:
	player_name = data.get("player_name", DEFAULTS["player_name"])
	visit_number = data.get("visit_number", DEFAULTS["visit_number"])
	dialogue_index = data.get("dialogue_index", 0)
	choices_made.assign(data.get("choices_made", []))
	affection_meter = data.get("affection_meter", DEFAULTS["affection_meter"])
	current_location = data.get("current_location", DEFAULTS["current_location"])
