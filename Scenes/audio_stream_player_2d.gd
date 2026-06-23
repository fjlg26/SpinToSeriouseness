extends AudioStreamPlayer2D
@export var defaultSound : AudioStream
@export var loop : bool = false
@export var sonidos : Array[AudioStream]


func playSound():
	stream = defaultSound
