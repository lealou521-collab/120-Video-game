extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Tracks how many times each location has been visited
var location_visits = {
	"HH": 0,
	"EV3": 0,
	"E7": 0,
	"DC": 0,
	"SLC": 0,
	"MC": 0
}

# Stores the current location
var current_location: String = ""
var current_scene: String = ""

func visit_location(location: String):
	current_location = location
	# Increase visit count
	location_visits[location] += 1
	# Return visit number
	return location_visits[location]    


func get_visit_count(location: String):
	return location_visits.get(location, 0)
