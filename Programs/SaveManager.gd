#Documentation
#Asher du Plooy (ADP)
extends Node
#Emitted after a succesful save, with slot number
signal game_saved(slot: int)
#Emitted after a succesful load, with slot number
signal game_loaded(slot: int)

#Base directory where all save files are stored
const SAVE_DIR: String = "user://saves/"

#Number of save slots available to the player
const MAX_SLOTS: int = 3

#Current save format version. Increment this when the save structure changes
const CURRENT_SAVE_VERSION: int = 1

func _ready() -> void:
	#Ensure the saves directory exists when the game starts
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	
	#Deletes every save (ONLY for TESTING)
	#var absolute_path = ProjectSettings.globalize_path(SAVE_DIR)
	#DirAccess.make_dir_recursive_absolute(absolute_path)
	#for i in range(MAX_SLOTS):
		#delete_save(i)

func save_game(slot: int) -> bool:
	"""
	Save the current game state to the given slot (0-index)
	Reads all data from the GameState autoload and writes it to a file
	"""
	var success = _save_json(slot)
	if success:
		game_saved.emit(slot)
	return success

func load_game(slot: int) -> bool:
	"""
	Load game state from the given slot (0-index).
	Reads the file and writes all data back into the GameState autoload.
	Returns true if the load succeeded, false otherwise.
	"""
	var success: bool = false
	success = _load_json(slot)
	if success:
		game_loaded.emit(slot)
	return success

func has_save(slot: int) -> bool:
	"""
	Checks whether a save file exists for the specified slot.
	Returns true if the JSON save file exists, false otherwise.
	"""
	return FileAccess.file_exists(_get_path(slot, "json"))

func get_save_info(slot: int) -> Dictionary:
	"""
	Retrieves information about a save file, including its timestamp.
	Opens and reads the JSON save file associated with the specified slot.
	Returns the timestamp if the file exists and contains valid dictionary data.
	Returns the dictionary containing the save timestamp
	If the file doesn't exist returns an empty dictionary
	"""
	var path := _get_path(slot, "json")
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file:
			var data = JSON.parse_string(file.get_as_text())
			if data is Dictionary:
				return {"timestamp": data.get("timestamp","")}
	return {}

func delete_save(slot: int) -> void:
	"""
	Deletes all save files associated with the specified slot.
	Removes the JSON belonging to the save slot. Files that do not exist are skipped.
	"""
	for ext in ["json", "dat", "tres"]:
		var path := _get_path(slot, ext)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

func _get_path(slot: int, extension: String) -> String:
	"""
	Returns the directory path for the associated slot as a string 
	"""
	return SAVE_DIR + "slot_%d.%s" % [slot, extension]


func _save_json(slot: int) -> bool:
	"""
	Saves the current game state and related data to a JSON file.
	Collects the current game state, individual character affection levels, and location visit information. 
	Converts the collected data into a JSON string and writes it to the specified save slot.
	
	Returns true if the JSON file was successfully written, false if the file could not be opened.
	"""
	#Get all game states as a dictionary
	var data: Dictionary = GameState.to_dict()
	#Save individual affection levels
	data["affection_levels"] = AffectionManager.to_dict()
	#Save location visits
	data["location_data"] = LocationManager.to_dict()
	#Convert the dictionary to a JSON string
	#The second argument adds indentation for readability (2 spaces).
	var json_string: String = JSON.stringify(data, "	")
	#Open the file for writing. FileAccess.open() returns null on failure
	var file := FileAccess.open(_get_path(slot, "json"), FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: Failed to open JSON file for writing: "+ error_string(FileAccess.get_open_error()))
		return false
	file.store_string(json_string)
	file.close()
	return true

func _load_json(slot: int) -> bool:
	"""
	Loads game data from a JSON save file. Checks whether the save file exists, opens it, and parses its contents.
	Converts dialogue_index back to an integer and migrates older save files
	Once validated, the data is applied to GameState, AffectionManager, and LocationManager.
	
	Return true if the save data was successfully loaded and applied.
	False if the file is missing, cannot be opened, or contains invalid JSON.
	
	"""
	var path := _get_path(slot, "json")

	#Always check if the file exists before trying to open it.
	if not FileAccess.file_exists(path):
		push_warning("SaveManager: No JSON save file found at " + path)
		return false

	#Open the file for reading.
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("SaveManager: Failed to open JSON file for reading: " + error_string(FileAccess.get_open_error()))
		return false

	#Read the entire file as a string and parse it as JSON.
	var json_string: String = file.get_as_text()
	var data = JSON.parse_string(json_string)

	#JSON.parse_string() returns null if parsing fails.
	if data == null or not data is Dictionary:
		push_error("SaveManager: Failed to parse JSON save file")
		return false

	#JSON doesn't distinguish int from float — dialogue_index comes back as float.
	#We need to explicitly cast it back to int.
	if data.has("dialogue_index"):
		data["dialogue_index"] = int(data["dialogue_index"])

	#If the save is from an older version, upgrade it before applying.
	if data.get("save_version", 1) < CURRENT_SAVE_VERSION:
		data = _migrate_save_data(data)

	#Apply the loaded data to GameState.
	GameState.from_dict(data)
	AffectionManager.from_dict(data.get("affection_levels", {}))
	LocationManager.from_dict(data.get("location_data", {}))
	return true

func _migrate_save_data(data: Dictionary) -> Dictionary:
	"""
	Updates older save data to match the current save file structure.
	Checks the save version and applies the necessary changes to ensure
	compatibility with the current version of the game.
	
	Returns the updated save data dictionary.
	"""
	var version: int = data.get("save_version", 1)
	if version < 2:
		data["save_version"] = 2

	return data
