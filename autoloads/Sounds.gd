extends Node

var scene
var music_stream:AudioStreamPlayer
var ambient_stream:AudioStreamPlayer

func _ready():
	load("res://assets/sfx/music01.ogg")
	load("res://assets/sfx/ambient.mp3")
	music_stream = AudioStreamPlayer.new()
	music_stream.bus = "MUSIC"
	add_child(music_stream)
	ambient_stream = AudioStreamPlayer.new()
	ambient_stream.bus = "MUSIC"
	add_child(ambient_stream)
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.get_bus_count() - 1, "SFX")
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.get_bus_count() - 1, "MUSIC")

func set_audio_scene(_scene):
	scene = _scene

func play_sound(id):
	var audio = AudioStreamPlayer.new()
	audio.bus = "SFX"
	add_child(audio)
	audio.stream = load("res://assets/sfx/"+id+".ogg")
	audio.play()
	yield(audio,"finished")
	audio.queue_free()

func play_ambient(id):
	ambient_stream.stream = load("res://assets/sfx/"+id+".ogg")
	ambient_stream.seek(0)
	ambient_stream.play()

func stop_ambient():
	ambient_stream.stop()
	
func play_music(id,pitch=1):
	music_stream.stream = load("res://assets/sfx/"+id+".ogg")
	music_stream.pitch_scale = pitch
	music_stream.seek(0)
	music_stream.play()

func set_sfx_vol(val):
	var db = (val-100)*0.33
	var bus_index = AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(bus_index, db )
	AudioServer.set_bus_mute(bus_index, (val==0) )

func set_music_vol(val):
	var db = (val-100)*0.33
	var bus_index = AudioServer.get_bus_index("MUSIC")
	AudioServer.set_bus_volume_db(bus_index, db )
	AudioServer.set_bus_mute(bus_index, (val==0) )
