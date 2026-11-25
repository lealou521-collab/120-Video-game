extends Control

@onready var dialogue_line = %DialogueLine
@onready var speaker_name = %SpeakerName

var current_visible_characters : int = 0

func change_line(character_name: Character.Name, line : String):
	speaker_name.text = Character.CHARACTER_DETAILS[character_name]["name"]
	current_visible_characters = 0
	dialogue_line.text = line
