#Documentation
#Asher du Plooy (ADP)
extends Node2D

#The textures for a full or empty heart
const HEART_FULL = preload("res://Assets/full_heart.png")
const HEART_EMPTY = preload("res://Assets/empty_heart.png")

#Creating a variable for the container that holds the 3 texturerects for the hearts
@onready var heart_container: HBoxContainer = %HeartContainer

#Empty string for current character that'll be set later on
var current_affection_character: String = ""

func _ready():
	"""
	Calls the AffectionManager when the scene is loaded
	In order to update the heart (empty -> full)
	"""
	AffectionManager.affection_changed.connect(_on_affection_changed)

func set_affection_character(character: String) -> void:
	"""
	Sets the current character to the affection character
	Changes their allocated hearts if the player makes a choice to increase affection
	"""
	current_affection_character = character
	update_heart_ui(AffectionManager.get_affection(character))

func _on_affection_changed(character: String, new_value: int) -> void:
	"""
	Returns the new affection level to update the heart ui
	Only if the current character is the same as the affection character
	"""
	if character == current_affection_character:
		update_heart_ui(new_value)

func update_heart_ui(affection: int) -> void:
	"""
	Updates the heart ui depedning on the affection integer
	Once i equals the affection the heart will update otherwise it'll stay empty
	"""
	var hearts = heart_container.get_children()
	for i in range(hearts.size()):
		if i < affection:
			hearts[i].texture = HEART_FULL
		else:
			hearts[i].texture = HEART_EMPTY
