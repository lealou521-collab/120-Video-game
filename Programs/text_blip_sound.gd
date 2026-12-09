#Documentation
#Asher du Plooy (ADP)
extends AudioStreamPlayer

#Constant for the sound that will play when the text is loaded 
#for each character depending on their gender
const sounds : Dictionary = {
	"male": preload("res://Assets/Sounds/sfx-blipmale.wav"),
	"female": preload("res://Assets/Sounds/sfx-blipfemale.wav")
}

func play_sound(character_name : Character.Name):
	"""
	Plays the corresponding talking sfx depending on character's gender
	Gender is defined in the Character Details
	"""
	var character_gender = Character.CHARACTER_DETAILS[character_name]["gender"]
	stream = sounds[character_gender]
	play()
