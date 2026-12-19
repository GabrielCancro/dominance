extends Control

var day = 0
var day_counter = 1
var level = 1
var max_days = 0
var no_created_monsters = []

func _ready():
	max_days = LevelManager.current_level_data.total_days
	$TextureProgress/Label4.text = str(max_days)
	$TextureProgress.value = 9999
	day_counter = 1

func add_day():
	Effects.scaled_from($TextureProgress)
	day_counter += 1
	if day>=max_days: 
		$TextureProgress/Label4.text = ""
		return
	day += 1
	LevelManager.create_no_created_monsters()
	LevelManager.create_monsters()
	$Label.text = str(day)
	$TextureProgress/Label4.text = str(max_days-day)
	$TextureProgress.max_value = max_days
	#$TextureProgress.value = day
