extends Node

var card_descriptor
var hand_cards = [null,null,null,null,null]
var DeckNode
var DiscardNode
var HandBoxNode
var TempGoldNode
var StashNode
var Cards = [
	{"code":"militia", "ico":null, "cost":2, "burn":true}, #4
	{"code":"soldier", "ico":null, "cost":3,"burn":true},
	{"code":"market", "ico":null, "cost":3, "burn":true},
	{"code":"wind", "ico":null, "cost":1, "burn":true},
	#{"code":"gold1", "ico":null, "cost":0, "burn":false},
	{"code":"gold2", "ico":null, "cost":0, "burn":true},
	{"code":"teasure", "ico":null, "cost":3, "burn":true},
	{"code":"house", "ico":null, "cost":3, "burn":true, "destroy_on_use":true},
	{"code":"advance", "ico":null, "cost":1, "burn":true},
	{"code":"thundre", "ico":null, "cost":3, "burn":true},
	{"code":"chest", "ico":null, "cost":0, "burn":true},
	{"code":"heal", "ico":null, "cost":2, "burn":true},
	{"code":"explode", "ico":null, "cost":3, "burn":true, "destroy_on_use":true},
	{"code":"train", "ico":null, "cost":2, "burn":true},
	{"code":"torment", "ico":null, "cost":3, "burn":true, "destroy_on_use":true},
	{"code":"cobweb", "ico":null, "cost":2, "burn":false, "destroy_on_use":true},
	{"code":"train_arc", "ico":null, "cost":2, "burn":true},
	{"code":"rear", "ico":null, "cost":1, "burn":true},
]

signal use_card(code)
signal burn_card(code)
signal end_burn_to_pay()

func _ready():
	#INITIALIZE CARDS
	for c in Cards: c["ico"] = load("res://assets/ico_cards/"+c["code"]+".jpg")

func init_card_manager():
	hand_cards = [null,null,null,null,null]

func get_card_data(_code):
	for c in Cards: 
		if c["code"]==_code: return c
	return null

func get_rnd_card():
	return Cards[ randi()%Cards.size() ]

func show_card_description(card_node):
	if !card_descriptor: return
	card_descriptor.set_target(card_node)
	card_descriptor.show_panel()

func hide_card_description(card_node):
	if card_descriptor && card_descriptor.card_target == card_node:
		card_descriptor.hide_panel()

func _card_deck_to_hand():
	#print("DECK TO HAND")
	for i in range(hand_cards.size()):
		if hand_cards[i]: continue
		else:
			#print("CREATE NEW CARD")
			Sounds.play_sound("card1")
			var new_card = load("res://prefabs/Card.tscn").instance()
			get_node("/root/Game/RegionBottom").add_child(new_card)
			new_card.rect_global_position = DeckNode.rect_global_position
			var card_data = DeckNode.pull_card()
			if !card_data: return null
			new_card.set_data( card_data )
			hand_cards[i] = new_card
			Effects.move_to(new_card,HandBoxNode.get_child(i).rect_global_position)
			update_cards_warnings()
			return new_card
	return null

func get_cards():
	while _card_deck_to_hand():
		yield(get_tree().create_timer(.2),"timeout")
		if(DeckNode.cards.size()<=0):
			yield(get_tree().create_timer(.7),"timeout")
			var start_discard_pos = DiscardNode.rect_global_position
			Effects.move_to(DiscardNode,DeckNode.rect_global_position) 
			yield(get_tree().create_timer(.5),"timeout")
			DeckNode.set_card_array( DiscardNode.get_all_cards() )
			DiscardNode.rect_global_position = start_discard_pos
			yield(get_tree().create_timer(.3),"timeout")
	yield(get_tree().create_timer(.4),"timeout")
	Global.set_stop_mouse(false)

func use_card(card_node):
	Global.set_stop_mouse(true)
	if check_can_pay(card_node):
		var code = card_node.data.code
		var conditions_ok = true
#		var add_gold_to_end = false
		if(CardUsage.has_method("condition_card_"+code)): 
			conditions_ok = CardUsage.call("condition_card_"+code,card_node)
		if(conditions_ok && CardUsage.has_method("use_card_"+code)): 
				pay_card(card_node)
				yield(self,"end_burn_to_pay")
				Effects.move_to(card_node,card_node.rect_global_position+Vector2(0,-40))
				Sounds.play_sound("card2")
				yield(get_tree().create_timer(.2),"timeout")
				TempGoldNode.set_gold(0)
				CardUsage.call("use_card_"+code,card_node)
				yield(CardUsage,"end_usage")
				yield(get_tree().create_timer(.2),"timeout")
				if card_node.data.get("destroy_on_use",false): 
					card_node.destroy_fx()
					yield(get_tree().create_timer(.4),"timeout")
				var card_index = hand_cards.find(card_node)
#				print("CARD INDEX ",card_index)
#				if card_index in [1,3]:
#					add_gold_to_end = true
				Effects.disappear(card_node,Vector2(0,-20))
				hand_cards[card_index] = null
				if card_node.data.get("destroy_on_use",false)==false: 
					DiscardNode.add_card(code)
#				if add_gold_to_end:
#					yield(get_tree().create_timer(.3),"timeout")
#					TempGoldNode.add_gold(1)
	else:
		yield(get_tree().create_timer(.3),"timeout")
		TempGoldNode.show_low_gold()
		yield(get_tree().create_timer(.4),"timeout")
	yield(get_tree().create_timer(.2),"timeout")
	update_cards_warnings()
	Global.set_stop_mouse(false)

func check_can_pay(current_card_node):
	var need_cards = current_card_node.data.cost
	for c_node in hand_cards:
		if need_cards<=0: continue
		if c_node==null: continue
		c_node.set_burn_frame(false)
		if c_node==current_card_node: continue
		if c_node.data.get("burn",false)==false: continue
		c_node.set_burn_frame(true)
		need_cards -= 1
		if c_node.data.code=="gold2": need_cards -= 1
	if need_cards>0 and StashNode.stash_gold>=need_cards:
		StashNode.show_gold_reduction(need_cards)
		need_cards = 0
	return (need_cards<=0)

func pay_card(current_card_node):
	StashNode.show_gold_reduction(0)
	var need_cards = max(0, current_card_node.data.cost)
	if need_cards>0: 
		for c_node in hand_cards:
			if c_node==null: continue
			if c_node==current_card_node: continue
			if c_node.data.get("burn",false)==false: continue
			need_cards -= 1
			if c_node.data.code=="gold2": 
				need_cards -= 1
				TempGoldNode.add_gold(1)
			burn_card(c_node)
			TempGoldNode.add_gold(1)
			yield(get_tree().create_timer(.5),"timeout")
			if need_cards<=0: break
	for i in range(need_cards): 
		StashNode.add_stash_gold(-1)
		TempGoldNode.add_gold(1)
		yield(get_tree().create_timer(.5),"timeout")
	yield(get_tree().create_timer(.1),"timeout")
	emit_signal("end_burn_to_pay")

func reset_all_burn_frames():
	StashNode.show_gold_reduction(0)
	for c_node in hand_cards:
		if c_node==null: continue
		c_node.set_burn_frame(false)

func burn_card(card_node):
	Global.set_stop_mouse(true)
	for i in range(hand_cards.size()):
		if hand_cards[i]!=card_node: continue
		else:
			card_node.animate_burn()
			yield(get_tree().create_timer(.3),"timeout")
			hand_cards[i] = null
			DiscardNode.add_card(card_node.data.code)
			emit_signal("burn_card")
			yield(get_tree().create_timer(.2),"timeout")
			break
	Global.set_stop_mouse(false)

func update_cards_warnings():
	for card in hand_cards:
		if !is_instance_valid(card): continue
		if(CardUsage.has_method("warning_card_"+card.data.code)): 
			CardUsage.call("warning_card_"+card.data.code,card)
