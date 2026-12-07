#AI Disclosure
#ChatGPT, November 28 2026
#Planning
#Prompt: Give me a detailed plan on how to create an affection system that increases or decreases based on the player choices
#and every interactable character has their own individual affection meters
#+ how would I link this to main_scene? Through process_current_line()?
#+ Can I add this in the .json file

#Reflection: I was able to understand how to create a personalized affection system as well as
#how to implement it into my JSON file processing in my main_scene file

#Documentation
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
	affection_levels[character] = affection_levels[character] + amount
	#Ensuring that the affection can't go above 3 or below 0
	if affection_levels[character] == 0 or affection_levels[character] == 3:
		return
	#Emits a signal that the affection was changed to be received by AffectionManager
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
