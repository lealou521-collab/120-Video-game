extends Node2D
@onready var sprite = %Sprite2D

func _ready():
	##MAKE CHARACTER FADE IN (previous tut)
	pass

func change_character(character_name : Character.Name):
	var sprite_frames = Character.CHARACTER_DETAILS[character_name]["sprite_frames"]
	sprite.sprite_frames = sprite_frames
	
func play_idle_animation():
	sprite.play("idle")
