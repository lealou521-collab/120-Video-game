extends Node2D

@onready var character = %Character
@onready var dialogue_ui = %"Dialogue UI"

var dialogue_index : int = 0
var dialogue_lines : Array = []


# Called when the node enters the scene tree for the first time.
func _ready():
	#load dialogue
	dialogue_lines = load_dialog("res://resources/story/story.json")
	#Process first line of dialogue
	dialogue_index = 0
	process_current_line()


func _input(event):
	if event.is_action_pressed("next_line"):
		if dialogue_index < len(dialogue_lines) - 1:
			dialogue_index += 1
			process_current_line()


func process_current_line():
	var line = dialogue_lines[dialogue_index]
	#check if this is a goto command
	if line.has("goto"):
		dialogue_index =  get_anchor_position(line["goto"])
		process_current_line()
		return
	
	#Check if this is just an anchor declaration
	if line.has("anchor"):
		dialogue_index += 1
		process_current_line()
		return
	
	#reading line of dialogue
	var character_name = Character.get_enum_from_string(line["speaker"])
	dialogue_ui.change_line(character_name, line["text"])
	#character.change_character(character_name)

func get_anchor_position(anchor: String):
	#Find the anchor entry with matching name
	for i in range(dialogue_lines.size()):
		if dialogue_lines[i].has("anchor") and dialogue_lines[i]["anchor"] == anchor:
			return i
			
	printerr("Error: Could not find anchor:" + anchor)
	return null

func load_dialog(file_path):
	# Check if file exists
	if not FileAccess.file_exists(file_path):
		printerr("Error: File does not exist: ", file_path)
	#Open the file
	var file = FileAccess.open(file_path, FileAccess.READ)
	#failing in opening file
	if file == null:
		printerr("Error: Failed to open file: ", file_path)
	#read the content as text
	var content = file.get_as_text()
	#parse json and transform into array
	var json_content = JSON.parse_string(content)
	#checking if there's content in json file
	if json_content == null:
		printerr("Error: Failed to parse JSON from file: ", file_path)
	
	return json_content
