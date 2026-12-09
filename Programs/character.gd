#Documentation
#Asher du Plooy (ADP)
extends Node2D
@onready var sprite = %Sprite2D
var current_character = null

func change_character(character_name : Character.Name):
	"""
	Returns the corresponding character sprite for the defined speaker in the .json file
	If the character is already the required character no change is made
	Changes the character sprite by calling the CHARACTER_DETAIL constant
	"""
	if current_character == character_name:
		return
	current_character = character_name
	
	var sprite_texture = Character.CHARACTER_DETAILS[character_name]["sprite_frames"]
	sprite.texture = sprite_texture
	sprite.visible = true
