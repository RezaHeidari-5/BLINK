extends  AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	stream = load("res://assets/audio/rain.wav")
	volume_db= -8.0
	play()
