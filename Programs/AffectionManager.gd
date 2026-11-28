extends Node

const MAX_AFFECTION = 4

# Individual affection scores
var affection_levels = {
	"ARTS": 0,
	"ENV": 0,
	"ENG": 0,
	"MATH": 0,
	"HEALTH": 0,
	"SCI": 0
	
}

# Change affection
func change_affection(character: String, amount: int):
	if not affection_levels.has(character):
		affection_levels[character] = 0
	affection_levels[character] = clamp(
	affection_levels[character] + amount, 0, MAX_AFFECTION)
	return affection_levels[character]


# Get affection
func get_affection(character: String) -> int:
	return affection_levels.get(character, 0)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
