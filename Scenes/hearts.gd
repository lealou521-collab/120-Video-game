extends Node2D

const HEART_FULL = preload("res://Assets/full_heart.png")
const HEART_EMPTY = preload("res://Assets/empty_heart.png")

@onready var heart_container: HBoxContainer = %HeartContainer
var current_affection_character: String = ""

func _ready():
	AffectionManager.affection_changed.connect(_on_affection_changed)

func set_affection_character(character: String) -> void:
	current_affection_character = character
	update_heart_ui(AffectionManager.get_affection(character))

func _on_affection_changed(character: String, new_value: int) -> void:
	if character == current_affection_character:
		update_heart_ui(new_value)

func update_heart_ui(affection: int) -> void:
	var hearts = heart_container.get_children()
	for i in range(hearts.size()):
		if i < affection:
			hearts[i].texture = HEART_FULL
		else:
			hearts[i].texture = HEART_EMPTY
