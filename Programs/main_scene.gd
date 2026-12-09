#Documentation
#Asher du Plooy (ADP)

extends Node2D

#Loads main scene default 2D layer before changing to the assets set in the .json file
#Creating variables for the 2D ui
@onready var background = %TextureRect
@onready var character = %Character
@onready var dialogue_ui = %"Dialogue UI"
@onready var next_sentence_sound = %NextSentenceSound

#Creating variables for the 2D ui
@onready var accept_button: Button = %Accept
@onready var reject_button: Button = %Reject
@onready var quit_button: Button = %QuitButton
@onready var welcome: RichTextLabel = %Welcome_to_Waterloo
@onready var acceptance_letter: TextureRect = %AcceptanceLetter
@onready var canvas_2: CanvasLayer = %CanvasLayer2
@onready var canvas_3: CanvasLayer = %CanvasLayer3
@onready var canvas_4: CanvasLayer = %CanvasLayer4

var transition_effect: String = "fade"
var dialogue_file: String = ""
var dialogue_index : int = 0
var dialogue_lines : Array = []
var choices_made: Array[String] = []
var current_story_name: String = ""


func _ready():
	#Hide Letter Screen nodes
	canvas_3.visible = false
	canvas_4.visible = false
	quit_button.visible = false
	welcome.visible = false
	
	if !SceneManager.next_dialogue_file.is_empty():
		dialogue_file = SceneManager.next_dialogue_file
		SceneManager.next_dialogue_file = ""
	else:
		dialogue_file = GameState.dialogue_file
	
	current_story_name = get_story_name(dialogue_file)
	dialogue_index = GameState.get_story_index(dialogue_file)
	#Connect the letter button inputs to a function
	accept_button.pressed.connect(_on_accept_button_pressed)
	reject_button.pressed.connect(_on_reject_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	#load dialogue
	dialogue_lines = load_dialogue(dialogue_file)
	dialogue_ui.choice_selected.connect(_on_choice_selected)
	dialogue_ui.save_requested.connect(_on_save_requested)
	dialogue_ui.load_requested.connect(_on_load_requested)
	
	SceneManager.transition_out_completed.connect(_on_transition_out_completed)
	SceneManager.transition_in_completed.connect(_on_transition_in_completed)
	SaveManager.game_loaded.connect(_on_game_loaded)
	SceneManager.transition_in()


func _input(event):
	"""
	Handles player input during dialogue.
	Checks whether the player has pressed the "next_line" input action.
	If the current dialogue line has no choices, the function skips the text animation or advances to the next dialogue line. 
	When advancing, it plays the next sentence sound and processes the new line.
	"""
	var line = dialogue_lines[dialogue_index]
	var has_choices = line.has("choices")
	if event.is_action_pressed("next_line") and not has_choices:
		if dialogue_ui.animate_text:
			dialogue_ui.skip_text_animation()
		else:
			if dialogue_index < len(dialogue_lines) - 1:
				dialogue_index += 1
				next_sentence_sound.play()
				process_current_line()

func _sync_game_state() -> void:
	"""
	Updates the GameState variables
	"""
	GameState.set_story_index(current_story_name, dialogue_index)
	GameState.dialogue_file = dialogue_file

func _on_game_loaded(_slot: int) -> void:
	"""
	Loads the GameState associated with the save file
	"""
	SceneManager.next_dialogue_file = ""
	#Reload the scene to apply the loaded state
	SceneManager.change_scene("res://scenes/main_scene.tscn")

func get_story_name(file_path: String) -> String:
	"""
	Returns the current story file path
	"""
	return file_path

func process_current_line():
	"""
	Determines the type of instruction contained in the current dialogue line
	and performs the corresponding action. 
	"""
	var line = dialogue_lines[dialogue_index]
	
	#Check if this is the end of our scene
	if line.has("next_scene"):
		var building = line["building"]
		var next_scene = line["next_scene"]
		dialogue_file = "res://Resources/story/" + building + "/" + next_scene + ".json" if !next_scene.is_empty() else ""
		LocationManager.visit_location(building)
		transition_effect = line.get("transition","fade")
		SceneManager.transition_out(transition_effect)
		return 
	
	#Check if we need to change the location
	if line.has("location"):
		GameState.current_location = line["location"]
		#Change the background
		var background_file = "res://Assets/Background/" + line["location"] +".jpg"
		background.texture = load(background_file)
		#Proceed to next line without waiting for user input
		dialogue_index += 1
		_sync_game_state()
		process_current_line()
		return
	
	#Check if we need to return to Map/Home Screen
	if line.has("Home Screen"):
		dialogue_file = ""
		#Direct to UW_Map
		transition_effect = line.get("transition","fade")
		SceneManager.transition_out(transition_effect)
		SceneManager.change_scene("res://Scenes/UW_Map.tscn")
		return
	
	#Check if the letter screen needs to be made visible
	if line.has("Letter Screen"):
		canvas_2.visible = false
		canvas_3.visible = true
		canvas_4.visible = true
		
		dialogue_file = ""
		background.texture = load("res://Assets/Background/cherry_blossoms.jpg")
		#Direct to letter screen
		var letter_file =  "res://Assets/acceptance letters/"+ line["Letter Screen"]+ "_" +"letter"+".png"
		acceptance_letter.texture = load(letter_file)
		return
	
	#Check if this is a goto command
	if line.has("goto"):
		dialogue_index =  get_anchor_position(line["goto"])
		_sync_game_state()
		process_current_line()
		return
	
	#Check if this is just an anchor declaration
	if line.has("anchor"):
		dialogue_index += 1
		_sync_game_state()
		process_current_line()
		return
	
	if line.has("choices"):
		#display choices
		dialogue_ui.display_choices(line["choices"])
		
	else:
		#reading line of dialogue
		var character_name = Character.get_enum_from_string(line["speaker"])
		# Switch character sprite
		dialogue_ui.hearts.set_affection_character(line["speaker"])
		character.change_character(character_name)
		dialogue_ui.change_line(character_name, line["text"])

func get_anchor_position(anchor: String):
	"""
	Find the anchor entry with matching name and continue the dialogue processing from that line
	"""
	#Find the anchor entry with matching name
	for i in range(dialogue_lines.size()):
		if dialogue_lines[i].has("anchor") and dialogue_lines[i]["anchor"] == anchor:
			return i
			
	printerr("Error: Could not find anchor:" + anchor)
	return null

func load_dialogue(file_path):
	"""
	Loads and parses dialogue data from a JSON file. 
	Checks whether the specified file exists, opens it for reading, and retrieves its contents.
	Returns the JSON file mentioned
	If the file doesn't exist, cannot be opened or is invalid returns an empty array
	"""
	#Check if file exists
	if not FileAccess.file_exists(file_path):
		printerr("Error: File does not exist: ", file_path)
		return []
	#Open the file
	var file = FileAccess.open(file_path, FileAccess.READ)
	#Failing in opening file
	if file == null:
		printerr("Error: Failed to open file: ", file_path)
		return []
	#read the content as text
	var content = file.get_as_text()
	#Parse json and transform into array
	var json_content = JSON.parse_string(content)
	#Checking if there's content in json file
	if json_content == null:
		printerr("Error: Failed to parse JSON from file: ", file_path)
		return []
	
	return json_content

func _on_choice_selected(choice : Dictionary):
	"""
	Handles the player's selection of a dialogue choice. Updates the AffectionManaer and dialogue index
	Plays the next sentence sound after processing.
	"""
	choices_made.append(choice["goto"])
	#Get affection changes from .json file
	var affection_changes = choice.get("affection",{})
	#Apply affection changes
	for person in affection_changes:
		var amount = affection_changes[person]
		AffectionManager.change_affection(person, amount)
	dialogue_index = get_anchor_position(choice["goto"])
	process_current_line()
	next_sentence_sound.play()

func _on_transition_out_completed():
	"""
	Transitions out between dialogue files. If a new dialogue file has been specified, loads its dialogue data
	and resets the dialogue index. 
	Skips any initial location instructions, updates the current game location and background, and changes the  displayed character if the first dialogue line contains a speaker.
	Once the new dialogue is prepared, starts the transition-in animation.
	
	If not dialogue file is provided returns the player to the map screen
	"""
	#Load new dialogue
	if !dialogue_file.is_empty():
		dialogue_lines = load_dialogue(dialogue_file)
		dialogue_index = 0
		while dialogue_index < dialogue_lines.size():
			var line = dialogue_lines[dialogue_index]
			if line.has("location"):
				GameState.current_location = line["location"]
				var background_file = "res://Assets/Background/" + line["location"] + ".jpg"
				background.texture = load(background_file)
				dialogue_index += 1
			else:
				break
		if dialogue_index < dialogue_lines.size():
			var first_line = dialogue_lines[dialogue_index]
			if first_line.has("speaker"):
				var character_name = Character.get_enum_from_string(first_line["speaker"])
				character.change_character(character_name)
		SceneManager.transition_in(transition_effect)
	else:
		SceneManager.change_scene("res://Scenes/UW_Map.tscn") #link back to university map etc

func _on_transition_in_completed():
	"""
	Process the current line to load in the background and speaker character
	"""
	process_current_line()

func _on_save_requested(slot: int) -> void:
	"""
	Updates the GameState with current progress and calls SaveManager to save the state to the picked slot
	"""
	#Update GameState with current progress
	_sync_game_state()
	var success = SaveManager.save_game(slot)
	if success:
		slot += 1

func _on_load_requested(slot: int) -> void:
	"""
	Loads the selected slot
	"""
	SaveManager.load_game(slot)

func _on_accept_button_pressed():
	"""
	Reveals the ui for the letter acceptance scene
	Showing the Welcome text and disabling the two buttons to prevent further input
	"""
	reject_button.disabled = true
	accept_button.disabled = true
	#Reveal welcome to UW text box
	welcome.visible = true
	#Reveal quit button
	quit_button.visible = true

func _on_reject_button_pressed():
	"""
	Returns the player to the map through a fade transition
	"""
	SceneManager.transition_out("fade")
	SceneManager.change_scene("res://Scenes/UW_Map.tscn")

func _on_quit_button_pressed():
	"""
	Fades the game out before quittting
	"""
	SceneManager.transition_out("fade")
	get_tree().quit()
