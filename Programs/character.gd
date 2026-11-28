extends Node2D
@onready var sprite = %Sprite2D
var current_character = null

func _ready():
	##MAKE CHARACTER FADE IN (previous tut)
	pass

func change_character(character_name : Character.Name):
	if current_character == character_name:
		return
	current_character = character_name
	
	var sprite_texture = Character.CHARACTER_DETAILS[character_name]["sprite_frames"]
	sprite.texture = sprite_texture
	sprite.visible = true
