#Asher du Plooy (ADP)
extends Node

#Signals to the autoload (AffectionManager) that the affection needs to be updated
#Emitted by change_affection which is called when choices are selected in main_scene
signal affection_changed(character: String, new_value: int)

#Creates a constant variable for the Max affection for every character
const MAX_AFFECTION = 3

#Individual affection scores
var affection_levels = {
	"ARTS": 0,
	"ENV": 0,
	"ENG": 0,
	"MATH": 0,
	"HEALTH": 0,
	"SCI": 0
}

#Change affection for an individual character
func change_affection(character: String, amount: int):
	"""(str, int) -> (int)
	Returns the affection_levels after changing it according to the int in the .json file
	Edits the character's affection levels in the affection_levels dictionary
	"""
	#If the character is present in the dictionary
	if not affection_levels.has(character):
		affection_levels[character] = 0
	
	#Editing the amount based on the inputted number from the .json file (1 or -1)
	affection_levels[character] = clamp(
	affection_levels[character] + amount, 0, MAX_AFFECTION)
	affection_changed.emit(character, affection_levels[character])
	return affection_levels[character]

#Get affection from the affection_level dictionary
func get_affection(character: String) -> int:
	"""(str) -> int
	Returns the current affection integer for the specified character
	"""
	return affection_levels.get(character, 0)

#Save affection data
func to_dict() -> Dictionary:
	"""
	Returns a duplicate of the affection_level dictionary for the SaveManager
	"""
	return affection_levels.duplicate(true)


#Load affection data
func from_dict(data: Dictionary) -> void:
	"""
	Loads the character affection levels based on the data from the save
	"""
	for character in affection_levels:
		affection_levels[character] = int(data.get(character, 0))
	# Restore any additional characters
	for character in data:
		if not affection_levels.has(character):
			affection_levels[character] = int(data[character])

#Reset affection
func reset() -> void:
	"""
	Resets the affection integer of every character to 0
	"""
	for character in affection_levels:
		affection_levels[character] = 0
