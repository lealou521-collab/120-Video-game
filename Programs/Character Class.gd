class_name Character
extends Node

const CHARACTER_DETAILS: Dictionary = {
	Name.ARTS: {
		"name": "ARTS",
		"gender": "male",
		"sprite_frames":preload("res://Assets/Sprite/download.png")
	}
}

enum Name {
	ARTS
}

static func get_enum_from_string(string_value: String) -> int:
	var upper_string = string_value.to_upper()
	if Name.has(upper_string):
		return Name[upper_string]
	else:
		push_error("Invalid Character name: " + string_value)
		return -1
