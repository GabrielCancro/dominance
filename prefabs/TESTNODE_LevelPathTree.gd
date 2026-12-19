extends Node2D

var PATH_DATA = {
}
var PathNode


# Called when the node enters the scene tree for the first time.
func _ready():
	PathNode = $PathNode
	remove_child($PathNode)
	t1_create_path_data(12)
	t2_create_all_node()
	#t3_connect_all_nodes()
	t4_draw_all_lines()

func _process(delta):
	if Input.is_action_pressed("ui_right"):
		position.x += delta*200
	if Input.is_action_pressed("ui_left"):
		position.x -= delta*200

func t1_create_path_data(sides_amount):
	var row_nodes = [0,0,1,0,0]
	for s_index in range(sides_amount):
		var scode = "s"+str(s_index)
		PATH_DATA[scode] = {}
		var am = [1,2,2,2,3,3][randi()%6]
		for n_index in row_nodes.size():
			if row_nodes[n_index]!=1: continue
			var ncode = "n"+str(n_index)
			PATH_DATA[scode][ncode] = {
				"type":"level",
				"posx": s_index * 100, #+ rand_range(-30,30),
				"posy": - ((5/2) * 80) + (n_index * 80), # + rand_range(-20,20),
				"state": "free",
				"next_nodes": []
			}
			#connect one every
			var rnds = []
			rnds.append( clamp(n_index,0,4) )
			rnds.append( clamp(n_index+1,0,4) )
			rnds.append( clamp(n_index-1,0,4) )
			rnds.shuffle()
			var nx_nodes = PATH_DATA[scode][ncode]["next_nodes"]
			if !rnds[0] in nx_nodes: nx_nodes.append(rnds[0])
			if randf()<.5 and !rnds[1] in nx_nodes: nx_nodes.append(rnds[1])
			if randf()<.5 and !rnds[2] in nx_nodes: nx_nodes.append(rnds[2])
			row_nodes = [0,0,0,0,0]
			for nk in nx_nodes: row_nodes[nk] = 1
	print(JSON.print(PATH_DATA, "\t"))

func t2_create_all_node():
	for s_index in range(PATH_DATA.size()):
		var scode = "s"+str(s_index)
		for ncode in PATH_DATA[scode]:
			var _data = PATH_DATA[scode][ncode]
			var new_node = PathNode.duplicate()
			PATH_DATA[scode][ncode]["node"] = new_node
			add_child(new_node)
			new_node.name = scode+ncode
			new_node.get_node("Label").text = new_node.name
			new_node.position = Vector2(_data["posx"], _data["posy"])
			new_node.position = Vector2(_data["posx"], _data["posy"])
			var line_num = 0
			for ni in _data["next_nodes"]:
				line_num += 1
				var connected_node_name = "s"+str(s_index+1)+"n"+str(ni)
				var lst_node = get_node_or_null(connected_node_name)
				if lst_node!=null: 
					new_node.get_node("L"+str(line_num)).points[1] = lst_node.global_position - new_node.global_position

#func t3_connect_all_nodes():
#	for s_index in range(PATH_DATA.size()):
#		var scode = "s"+str(s_index)
#		for ncode in range(PATH_DATA[scode].size()):
#			var ncode = "n"+str(n_index)
#			var _data = PATH_DATA[scode][ncode]
#
#			#CONNECT WITH ONE BACK NODE
#			if s_index!=0:
#				var back_side_size = PATH_DATA["s"+str(s_index-1)].size()
#				var rnd_node = clamp(n_index-1+randi()%3,0,back_side_size-1)
#				PATH_DATA["s"+str(s_index-1)]["n"+str(rnd_node)]["next_nodes"].append(n_index)
#
#			#CONNECT WITH ON NEXT NODE
#			if s_index<PATH_DATA.size()-1:
#				var next_side_size = PATH_DATA["s"+str(s_index+1)].size()
#				var rnd_node = clamp(n_index-1+randi()%3,0,next_side_size-1)
#				PATH_DATA[scode][ncode]["next_nodes"].append(rnd_node)

func t4_draw_all_lines():
	for s_index in range(PATH_DATA.size()):
		var scode = "s"+str(s_index)
		for ncode in PATH_DATA[scode]:
			var _data = PATH_DATA[scode][ncode]
			var _node = _data["node"]
			var line_num = 0
			for ni in _data["next_nodes"]:
				line_num += 1
				var connected_node_name = "s"+str(s_index+1)+"n"+str(ni)
				var lst_node = get_node_or_null(connected_node_name)
				if lst_node!=null: 
					_node.get_node("L"+str(line_num)).points[1] = lst_node.global_position - _node.global_position
