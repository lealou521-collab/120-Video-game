#Documentation
#Asher du Plooy (ADP)
extends Node2D

#Creating variables for the 2D ui buttons
@onready var DC_button: Button = %DC
@onready var EV3_button: Button = %EV3
@onready var E7_button: Button = %E7
@onready var MC_button: Button = %MC
@onready var SLC_button: Button = %SLC
@onready var HH_button: Button = %HH

#Called when the node enters the scene tree for the first time.
func _ready():
	"""
	Transitions in the map every time
	Conencts every button to their allocated functions
	If the visits for the location the button is allocated for exceeds 3 (player has reached letter stage and rejected)
	then the button is disabled
	"""
	SceneManager.transition_in()
	DC_button.pressed.connect(_on_DC_pressed)
	EV3_button.pressed.connect(_on_EV3_pressed)
	E7_button.pressed.connect(_on_E7_pressed)
	MC_button.pressed.connect(_on_MC_pressed)
	SLC_button.pressed.connect(_on_SLC_pressed)
	HH_button.pressed.connect(_on_HH_pressed)
	
	#Disables the respective button if their location visits are over or equal to 3 
	DC_button.disabled = LocationManager.get_visit_count("DC") >= 3
	EV3_button.disabled = LocationManager.get_visit_count("EV3") >= 3
	E7_button.disabled = LocationManager.get_visit_count("E7") >= 3
	MC_button.disabled = LocationManager.get_visit_count("MC") >= 3
	SLC_button.disabled = LocationManager.get_visit_count("SLC") >= 3
	HH_button.disabled = LocationManager.get_visit_count("HH") >= 3

#All the functions below call the selec_location function for their own location
func _on_DC_pressed():
	select_location("DC")

func _on_EV3_pressed():
	select_location("EV3")

func _on_E7_pressed():
	select_location("E7")

func _on_MC_pressed():
	select_location("MC")

func _on_SLC_pressed():
	select_location("SLC")

func _on_HH_pressed():
	select_location("HH")


func select_location(location: String):
	"""
	Matches the inputted location and current visits to the .json file
	Sends the dialogue file path to the SceneManager
	"""
	#Record the visit
	var visit_number = LocationManager.visit_location(location)
	#Blocks the player from progressing if they don't meet the affection requirement
	if visit_number == -1:
		return
	#Determine which dialogue file to load
	var dialogue_path = ""
	match location:
		"HH":
			dialogue_path = "res://Resources/story/HH/visit_%d.json" % visit_number
		"EV3":
			dialogue_path = "res://Resources/story/EV3/visit_%d.json" % visit_number
		"E7":
			dialogue_path = "res://Resources/story/E7/visit_%d.json" % visit_number
		"SLC":
			dialogue_path = "res://Resources/story/SLC/visit_%d.json" % visit_number
		"MC":
			dialogue_path = "res://Resources/story/MC/visit_%d.json" % visit_number
		"DC":
			dialogue_path = "res://Resources/story/DC/visit_%d.json" % visit_number
	
	#Send the dialogue path to your dialogue scene
	SceneManager.next_dialogue_file = dialogue_path
	SceneManager.change_scene("res://Scenes/main_scene.tscn")
