extends Node2D

##Loads main scene default 2D layer before changing to the assets set in the .json file
@onready var background = %TextureRect
@onready var character = %Character
@onready var dialogue_ui = %"Dialogue UI"
@onready var next_sentence_sound = %NextSentenceSound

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


# Called when the node enters the scene tree for the first time.
func _ready():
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
	var line = dialogue_lines[dialogue_index]
	var has_choices = line.has("choices")
	if event.is_action_pressed("next_line") and not has_choices:
		if dialogue_ui.animate_text:
			dialogue_ui.skip_text_animation()
		else:
			if dialogue_index < len(dialogue_lines) - 1:
				dialogue_index += 1
				#next_sentence_sound.play()
				process_current_line()

func _sync_game_state() -> void:
	# Extract chapter_id from the file path (e.g. "res://story/chapter_1.json" -> "chapter_1")
	#GameState.chapter_id = dialogue_file.get_file().get_basename()
	GameState.set_story_index(current_story_name, dialogue_index)
	GameState.dialogue_file = dialogue_file

func _on_game_loaded(_slot: int) -> void:
	SceneManager.next_dialogue_file = ""
	# Reload the scene to apply the loaded state
	# GameState has already been updated by SaveManager
	SceneManager.change_scene("res://scenes/main_scene.tscn")

func get_story_name(file_path: String) -> String:
	return file_path

func process_current_line():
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
	
	#check if we need to return to Map/Home Screen
	#Fix transition from Scene to Home screen
	if line.has("Home Screen"):
		dialogue_file = ""
		#Direct to UW_Map
		transition_effect = line.get("transition","fade")
		SceneManager.transition_out(transition_effect)
		SceneManager.change_scene("res://Scenes/UW_Map.tscn")
		return
	
	if line.has("Letter Screen"):
		canvas_2.visible = false
		canvas_3.visible = true
		canvas_4.visible = true
		
		dialogue_file = ""
		background.texture = load("res://Assets/Background/cherry_blossoms.jpg")
		#Direct to letter screen
		var letter_file =  "res://Assets/acceptance letters/"+ line["Letter Screen"]+ "_" +"letter"+".png"
		acceptance_letter.texture = load(letter_file)
		transition_effect = line.get("transition","fade")
		#SceneManager.transition_out(transition_effect)
		return
	
	#check if this is a goto command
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
	#Find the anchor entry with matching name
	for i in range(dialogue_lines.size()):
		if dialogue_lines[i].has("anchor") and dialogue_lines[i]["anchor"] == anchor:
			return i
			
	printerr("Error: Could not find anchor:" + anchor)
	return null

func load_dialogue(file_path):
	# Check if file exists
	if not FileAccess.file_exists(file_path):
		printerr("Error: File does not exist: ", file_path)
		return []
	#Open the file
	var file = FileAccess.open(file_path, FileAccess.READ)
	#failing in opening file
	if file == null:
		printerr("Error: Failed to open file: ", file_path)
		return []
	#read the content as text
	var content = file.get_as_text()
	#parse json and transform into array
	var json_content = JSON.parse_string(content)
	#checking if there's content in json file
	if json_content == null:
		printerr("Error: Failed to parse JSON from file: ", file_path)
		return []
	
	return json_content

func _on_choice_selected(choice : Dictionary):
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
	#character.hide_character()
	#load new dialogue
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
	process_current_line()

func _on_save_requested(slot: int) -> void:
	# Update GameState with current progress
	_sync_game_state()
	var success = SaveManager.save_game(slot)
	if success:
		slot += 1

func _on_load_requested(slot: int) -> void:
	SaveManager.load_game(slot)

func _on_accept_button_pressed():
	reject_button.disabled = true
	accept_button.disabled = true
	#reveal welcome to UW text box
	welcome.visible = true
	#Reveal quit button
	quit_button.visible = true

func _on_reject_button_pressed():
	#Return to UW map
	SceneManager.transition_out("fade")
	SceneManager.change_scene("res://Scenes/UW_Map.tscn")

func _on_quit_button_pressed():
	#Transition out before quitting
	SceneManager.transition_out("fade")
	get_tree().quit()
