extends Node

signal affection_changed(character: String, new_value: int)

const MAX_AFFECTION = 3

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
	affection_changed.emit(character, affection_levels[character])
	return affection_levels[character]

# Get affection
func get_affection(character: String) -> int:
	return affection_levels.get(character, 0)

# Save affection data
func to_dict() -> Dictionary:
	return affection_levels.duplicate(true)


# Load affection data
func from_dict(data: Dictionary) -> void:
	for character in affection_levels:
		affection_levels[character] = int(data.get(character, 0))
	# Restore any additional characters
	for character in data:
		if not affection_levels.has(character):
			affection_levels[character] = int(data[character])

# Reset affection
func reset() -> void:
	for character in affection_levels:
		affection_levels[character] = 0
