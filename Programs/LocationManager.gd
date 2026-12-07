#AI Disclosure
#ChatGPT, November 26 2026
#Planning
#Prompt: Give me a high level plan to create an interactive map based on the code 
#I've given you before don't provide me any scripts 
#+ should I put the affection requirments in a dictionary
#+ describe the dictionary structure without using code

#Reflection: I was able to understand how to implement a large scale autoload similar to my SceneManager
#Additionally, it helped me decide how to organize the affection requirements and debug

#Documentation
#Asher du Plooy (ADP)
extends Node

#Locks the next scene in every location to the affection 
#the player has to have with its allocated character.
var affection_requirements = {
	"HH": {
		2: {
			"character": "ARTS",
			"affection": 1
			},
		3: {
			"character": "ARTS",
			"affection": 2
			}
			},
	"DC": {
		2: {
			"character": "SCI",
			"affection": 1
			},
		3: {
			"character": "SCI",
			"affection": 2
			}
			},
	"E7": {
		2: {
			"character": "ENG",
			"affection": 1
			},
		3: {
			"character": "ENG",
			"affection": 2
			}
			},
	"MC": {
		2: {
			"character": "MATH",
			"affection": 1
			},
		3: {
			"character": "MATH",
			"affection": 2
			}
			},
	"SLC": {
		2: {
			"character": "HEALTH",
			"affection": 1
			},
		3: {
			"character": "HEALTH",
			"affection": 2
			}
			},
	"EV3": {
		2: {
			"character": "ENV",
			"affection": 1
			},
		3: {
			"character": "ENV",
			"affection": 2
			}
			},
	}

#Tracks how many times each location has been visited
var location_visits = {
	"HH": 0,
	"EV3": 0,
	"E7": 0,
	"DC": 0,
	"SLC": 0,
	"MC": 0
}

#Stores the current location
var current_location: String = ""
#Stores the current scene -> which visit the player is on
var current_scene: String = ""

func visit_location(location: String):
	"""(str) -> (int)
	Increases the visit_count only if the player has the affection to access the scene
	Returns the next_visit value which updates the location_visits dictionary
	Otherwise the next scene stays locked and the functions returns -1 for the current_visit number
	"""
	if not location_visits.has(location):
		location_visits[location] = 0
		
	var current_visit = location_visits.get(location, 0)
	var next_visit = current_visit + 1
	#Check if this visit has an affection requirement
	if affection_requirements.has(location):
		var requirements = affection_requirements[location]
		if requirements.has(next_visit):
			var requirement = requirements[next_visit]
			var character = requirement["character"]
			var required_affection = requirement["affection"]
			#Check affection level
			if AffectionManager.get_affection(character) < required_affection:
				return -1
	#If requirements are met, increase visit count
	current_location = location
	location_visits[location] = next_visit
	return next_visit 

func get_visit_count(location: String):
	"""(str) -> (int)
	Returns the number of visits the player has made to the inputted location
	"""
	return location_visits.get(location, 0)

func increase_visit_from_continue(location: String):
	"""(str) -> (int)
	If the player clicks on the continue button after a dialogue scene 
	rather than the location button from the map the visit count will increase
	Returns the new visit number to the dictionary
	"""
	var current_visit = location_visits.get(location, 0)
	current_visit  += 1
	return current_visit

# Convert location data into a dictionary for saving
func to_dict() -> Dictionary:
	"""
	Returns the current visits, location and scene
	This will be called by the SaveManager to create a all emcompassing GameState to save
	"""
	return {
		"location_visits": location_visits.duplicate(true),
		"current_location": current_location,
		"current_scene": current_scene
	}

# Restore location data from a save file
func from_dict(data: Dictionary) -> void:
	"""
	Calls the below variables from the data in SaveManager when a save is loaded
	"""
	location_visits = data.get("location_visits", location_visits).duplicate(true)
	current_location = data.get("current_location", "")
	current_scene = data.get("current_scene", "")

# Reset location progress for a new game
func reset() -> void:
	"""
	Resets the value of every locations' visits to 0
	"""
	for location in location_visits:
		location_visits[location] = 0
	current_location = ""
	current_scene = ""
