extends Node

var current_level_data
var current_upgrades = []
var is_rain = false
var is_fog = false

var no_created_monsters = []

#var OLD_LEVELS = { # a:after day :condition day/every m:monster array
#	"P1":{"total_days":15,"grid_size":5},
#	"P1m":[#{"c":"day.1","m":["sb"]},
#		{"c":"day.1","m":["ss"]},{"c":"day.15","m":["ss"]},
#		{"c":"every.4","m":["ss"]}],
#
#	"P2":{"total_days":20,"grid_size":6},
#	"P2m":[ 
#		{"c":"day.2","m":["ss"]},{"c":"day.20","m":["sn"]},
#		{"c":"day.4","m":["sn"]},
#		{"c":"every.5","m":["ss"]},
#		{"c":"every.6","m":["sn"]}],
#
#	"P3":{"total_days":25,"grid_size":7, "rain":6},
#	"P3m":[ 
#		{"c":"day.2","m":["sn"]},{"c":"day.10","m":["sn"]},
#		{"c":"every.4","m":["wf"]},
#		{"c":"every.6","m":["ss"]},
#		{"c":"every.7","m":["sn"]}],
#
#	"P4":{"total_days":20,"grid_size":7, "fog":2},
#	"P4m":[ 
#		{"c":"day.2","m":["wf"]},{"c":"day.10","m":["ss"]},{"c":"day.20","m":["wf"]},
#		{"c":"every.4","m":["wf","ss"]},
#		{"c":"every.6","m":["wf"]},
#		{"c":"every.8","m":["wf"]}],
#
#	"P5":{"total_days":25,"grid_size":7, "fog":2},
#	"P5m":[ 
#		{"c":"day.2","m":["sn"]},
#		{"c":"every.3","m":["wf","ss","sp","sp"]},
#		{"c":"every.5","m":["wf","sn","sp"]}],
#
#	"P6":{"total_days":20,"grid_size":7, "fog":10},
#	"P6m":[ 
#		{"c":"day.2","m":["wf"]},
#		{"c":"every.3","m":["wf","ss","sn","sp"]},
#		{"a":10,"c":"every.2","m":["wf","ss","sn","sp"]},
#		{"c":"day.20","m":["wf"]},
#		{"c":"day.20","m":["wf"]}],
#
#	"P7":{"total_days":25,"grid_size":7, "rain":10},
#	"P7m":[
#		{"c":"day.1","m":["wf"]},
#		{"c":"every.3","m":["ss"]},
#		{"c":"every.6","m":["or"]},
#		{"c":"every.4","m":["wf"]}],
#
#	"P8":{"total_days":20,"grid_size":7, "rain":1,"fog":1},
#	"P8m":[ 
#		{"c":"day.19","m":["wf","sp"]},
#		{"c":"every.2","m":["wf","sp"]},
#		],
#
#	"P9":{"total_days":20,"grid_size":7, "rain":5,"fog":13},
#	"P9m":[ {"c":"day.1","m":["sn"]},{"c":"day.8","m":["sb"]},
#			{"c":"every.3","m":["ss","sn","sp"]}],
#
#	"P10":{"total_days":10,"grid_size":7},
#	"P10m":[{"c":"every.1","m":["ss","sn","sp","wf"]}],
#
#	"P11":{"total_days":20,"grid_size":7, "rain":5,},
#	"P11m":[{"c":"day.1","m":["sp"]}, 
#		{"c":"every.3","m":["ss","sn","sp","wf"]},
#		{"c":"every.5","m":["or"]},
#		{"c":"every.8","m":["sb"]}],
#
#	"P12":{"total_days":25,"grid_size":7,"fog":6,"rain":15},
#	"P12m":[{"c":"day.2","m":["sp"]}, 
#		{"a":5,"c":"every.2","m":["ss","sn","sp","wf"]},
#		{"c":"every.5","m":["or"]},
#		{"c":"every.10","m":["sb"]}]
#
#}

var LEVELS = {
	"P1": [
		"rain+ss","--","ss","--","--",
		"ss","--","--","ss","--","ss"
	],

	"P2": [
		"ss","--","sn+ss","sn","--",
		"--","ss","sn","--","ss",
		"--","sn","--","sn+ss"
	],

	"P3": [
		"sn","--","wf","ss+rain","sn","wf",
		"sn","wf+ss","--","sn","wf","--",
		"ss","wf","sn","--","wf+ss","--"
	],

	"P4": [
		"wf+fog","--","wf","wf","ss+wf","--",
		"ss","wf+wf","--","--","ss+wf","wf",
		"--","wf+wf"
	],

	"P5": [
		"sn+fog","wf","wf","ss","--","sp",
		"sn","sp","--","--","wf+sp","--",
		"ss","wf","sp","--","sp","sn"
	],

	"P6": [
		"wf","wf","--","ss","--","sn","fog",
		"sp+wf","--","ss+wf","sn","ss+sp","--",
		"wf+wf+wf"
	],

	"P7": [
		"wf","ss","wf","ss+or","--","wf+ss",
		"rain","ss+or+wf","--","--","ss+wf","--",
		"ss+or","wf","ss","--","ss+or+wf","--"
	],

	"P8": [
		"rain+fog+wf","--","sp","wf","sp","--",
		"wf","sp","--","wf","sp","wf","wf","sp"
	],

	"P9": [
		"sn","ss","rain","sn","sb","sp","--",
		"ss","fog","sn","--","sp","--","--"
	],

	"P10": [
		"ss+sn","sp","wf+ss","sn","sp+wf","ss","sn"
	],

	"P11": [
		"sp","ss","or+rain","sn","sb","sp","or",
		"wf","--","ss+or","sb","sn","--","or"
	],

	"P12": [
		"sp","--","or","ss+fog","--","sn",
		"sp+or+sb","wf","--","ss","or+rain+sn",
		"--","sp","wf+or+sb","--","ss","sn","or"
	]
}

func _ready():
#	LEVELS["P1m"].append({"c":"day.1","m":["sp"]})
	pass # Replace with function body.

#func level_generation():
#	for i in range(12):
#		var k = "P"+str(i+1)
#		LEVELS[k]["total_days"] = 25
#		LEVELS[k]["grid_size"] = 7
#		LEVELS[k]["fog"] = 3
#		LEVELS[k]["rain"] = 7
#

func set_current_level(code):
	no_created_monsters = []
	is_rain = false
	is_fog = false
	current_level_data = {"name":code, "total_days":LEVELS[code].size()}
	if code=="P1": current_level_data["grid_size"]=5
	elif code=="P2": current_level_data["grid_size"]=6
	else: current_level_data["grid_size"]=7
	return current_level_data

func create_no_created_monsters():
	var new_no_created_monsters = []
	for m in no_created_monsters:
		var created = get_node("/root/Game/Map").add_enemy_rnd_line(m)
		if !created: new_no_created_monsters.append(m)
	no_created_monsters = new_no_created_monsters

func create_monsters():
	var day = get_node("/root/Game/DayCounter").day
	var array = LEVELS[current_level_data.name]
	print("CREATING MONSTERS OF DAY ",day)
	for c in array[day-1].split("+"):
		if c=="rain":
			is_rain = true
			get_node("/root/Game/EventsMap").show_rain()
			yield(get_tree().create_timer(1),"timeout")
		elif c=="fog":
			is_fog = true
			get_node("/root/Game/EventsMap").show_fog()
			yield(get_tree().create_timer(1),"timeout")
		elif c=="--":
			continue
		else: 
			add_enemy(c)
			yield(get_tree().create_timer(.3),"timeout")
				
#func OLD_create_monsters():
##	add_debug_units()
##	if Global.tuto && day==2: add_enemy(["slime_small"])
#	var day = get_node("/root/Game/DayCounter").day
#	var statments = LEVELS[current_level_data.name+"m"]
#	if Global.demo && day==13: add_enemy(["sp"])
#	for st in statments:
#		print(st," DAY ",day)
#		var cs = st.c.split(".")
#		if "a" in st && day<st["a"]: continue
#		if cs[0]=="day" && day==int(cs[1]): 
#			add_enemy(st.m)
#			yield(get_tree().create_timer(.3),"timeout")
#		if cs[0]=="every" && day%int(cs[1])==0: 
#			add_enemy(st.m)
#			yield(get_tree().create_timer(.3),"timeout")
##		if day%3==0: add_enemy(["slime_small"])
##	elif level==2:
##		if day==2: add_enemy(["slime_small"])
##		if day==10: add_enemy(["slime_small","slime"])
##		if day%4==0: add_enemy(["slime_small"])
##		if day%7==0: add_enemy(["slime"])
##	elif level==3:
##		if day==6: add_enemy(["wolf"])
##		if day==10: add_enemy(["wolf"])
##		if day==18: add_enemy(["wolf"])
##		if day%4==0: add_enemy(["slime","slime_small"])
##		if day%7==0: add_enemy(["slime_small","slime","wolf"])
##	elif level==4:
##		if day%3==0: add_enemy(["slime","slime_small"])
##		if day%7==0: add_enemy(["slime","wolf"])
##		if day%15==0: add_enemy(["slime_big"])
##	elif level==5:
##		if day==1: add_enemy(["slime_small"])
##		if day==10: add_enemy(["orc"])
##		if day==18: add_enemy(["orc"])
##		if day%3==0: add_enemy(["slime","slime_small"])
##		if day%7==0: add_enemy(["slime","wolf"])
##		if day%15==0: add_enemy(["slime_big","orc"])
##	else:
##		if day%3==0: add_enemy(["slime_small","wolf"])
##		if day%5==0: add_enemy(["slime","wolf"])
##		if day%9==0: add_enemy(["slime_big","orc"])

func add_enemy(en):
#	arr.shuffle()
	var unit_name = UnitManager.get_name_by_smallkeys(en)
	var created = get_node("/root/Game/Map").add_enemy_rnd_line(unit_name)
	if !created: no_created_monsters.append(unit_name)

#func check_rain():
#	if !"rain" in current_level_data: return false
#	var DC = get_node("/root/Game/DayCounter")
#	if DC.day >= LevelManager.current_level_data.rain && !is_rain:
#		is_rain = true
#		get_node("/root/Game/EventsMap").show_rain()
#		return true
#	return false
#
#func check_fog():
#	if !"fog" in current_level_data: return false
#	var DC = get_node("/root/Game/DayCounter")
#	if DC.day >= LevelManager.current_level_data.fog && !is_fog:
#		is_fog = true
#		get_node("/root/Game/EventsMap").show_fog()
#		return true
#	return false

func shot_prob_thunders():
	#return amount of thunders
	if !is_rain: return 0
	var total_delay = 0.0
	for u in get_node("/root/Game/Map/Units").get_children():
		if(randf()>.20): continue
		var dy = rand_range(.3,.6)
		total_delay += dy
		throw_delay_thunder(total_delay,u)
	return total_delay+.5

func throw_delay_thunder(delay,unit):
	var mapNode = get_node("/root/Game/Map")
	var th = load("res://prefabs/magics/MagicThundre.tscn").instance()
	yield(get_tree().create_timer(delay),"timeout")
	mapNode.add_child(th)
	th.start_magic(unit)

func add_debug_units():
	yield(get_tree().create_timer(.5),"timeout")
	var m = get_node("/root/Game/Map")
	m.add_unit("spider",4,3)
	m.add_unit("spider",5,2)
	m.add_unit("wolf",5,3)
#	m.add_unit("orc",6,2)
#	m.add_unit("slime_small",4,1)
#	m.add_unit("slime_small",4,2)
	m.add_unit("slime_small",4,3)
	m.add_unit("slime",7,2)
	m.add_unit("slime_big",8,1)
#	m.add_unit("wolf",8,3)
	m.add_unit("militia",1,1)
	m.add_unit("militia",2,2)
	m.add_unit("militia",2,3)
#	m.add_unit("militia",2,2)
#	m.add_unit("soldier",2,3)
	get_node("/root/Game/EventsMap").show_fog()
