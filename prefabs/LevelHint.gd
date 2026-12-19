extends Control

var LevelData 
#var LevelEnemies

func _ready():
	visible = false
	if Global.mobile:
		$Sprite/AnimationPlayer.play("TouchIcon")
		$Sprite.visible = true

func show_level_data(node):
	if node.state<1: return
	if node.type!=0: return
	if !node.name in LevelManager.LEVELS: return
	LevelData = LevelManager.LEVELS[node.name]
	#LevelEnemies = LevelManager.LEVELS[node.name+"m"]
	$Panel/Desc.text = Lang.get_string("level")+" "+node.name.right(1)
	$Panel/Desc.text += "\n"+str(LevelData.size())+" "+Lang.get_string("days")
	#$Panel/Desc.text += "\n"+Lang.get_string("ground")+" 3x"+str(LevelData.grid_size)
	$Panel/Desc.text += "\n"+get_weather()
	$Panel/Desc.text += "\n"
	set_enemies()
	visible = true

func get_weather():
	var s = Lang.get_string("good_weather")
	var wt = {"rain":false, "fog":false}
	for st in LevelData: 
		if "rain" in st: wt["rain"] = true
		if "fog" in st: wt["fog"] = true
	if wt["rain"]: s= Lang.get_string("rain")
	if wt["fog"]: s= Lang.get_string("fog")
	if wt["rain"] && wt["fog"]: s= Lang.get_string("rain")+" & "+Lang.get_string("fog")
	return s

func set_enemies():
	for en in $HBox.get_children(): en.visible = false
	for st in LevelData:
		for c in st.split("+"):
			var node = $HBox.get_node_or_null(c)
			if node: node.visible = true
	var count = 0
	for en in $HBox.get_children(): if en.visible: count += 1
	if count <= 4: $HBox.add_constant_override("separation", -15)
	else: $HBox.add_constant_override("separation", -27)
