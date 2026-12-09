#Documentation
#Asher du Plooy (ADP)
class_name Character
extends Node

#A constant for every characters' details; name, gender and sprite to load
const CHARACTER_DETAILS: Dictionary = {
	Name.ARTS: {
		"name": "ARTS",
		"gender":"male",
		"sprite_frames":preload("res://Assets/Sprite/arts_dpt.png")
	},
	Name.ENV: {
		"name": "ENV",
		"gender":"female",
		"sprite_frames":preload("res://Assets/Sprite/environmental_dpt.png")
	},
	Name.ENG: {
		"name": "ENG",
		"gender":"female",
		"sprite_frames":preload("res://Assets/Sprite/engineering_dpt.png")
	},
	Name.MATH: {
		"name": "MATH",
		"gender":"male",
		"sprite_frames":preload("res://Assets/Sprite/math_dpt.png")
	},
	Name.SCI: {
		"name": "SCI",
		"gender":"female",
		"sprite_frames":preload("res://Assets/Sprite/science_dpt.png")
	},
	Name.HEALTH: {
		"name": "HEALTH",
		"gender":"male",
		"sprite_frames":preload("res://Assets/Sprite/health_dpt.png")
	}
}

#List of Names available for characters.
enum Name {
	ARTS,
	ENV,
	ENG,
	SCI,
	MATH,
	HEALTH,
}

static func get_enum_from_string(string_value: String) -> int:
	"""(str) -> (int)
	Returns the Name of the character if it exists in the Name list. 
	Otherwise it returns an error and -1
	"""
	#Retrieve the respective name from the JSON file speaker object
	var upper_string = string_value.to_upper()
	if Name.has(upper_string):
		return Name[upper_string]
	else:
		push_error("Invalid Character name: " + string_value)
		return -1
