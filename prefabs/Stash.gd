extends Button

var stash_gold = 0
var stash_penny = 0

func _ready():
	CardData.StashNode = self
	add_stash_gold(0)
	add_stash_penny(0)
	Effects.add_mouse_focuser(self,$BorderColor)
	$EmptyLabel.text = Lang.get_string("stash_empty")
	connect("button_down",self,"on_click")
	$Button.connect("button_down",self,"on_click_penny")
	show_gold_reduction(0)

func add_stash_gold(val=1):
	stash_gold += val
	if val>0: Sounds.play_sound("stash1")
	$GoldLabel.text = "x"+str(stash_gold)
	$EmptyLabel.visible = (stash_gold<=0)
	$GoldLabel.visible = (stash_gold>0)

func add_stash_penny(val=1):
	stash_penny += val
	if stash_penny>=5:
		stash_penny = 0
		add_stash_gold(1)
	for penny in $VBoxPenny.get_children():
		if penny.get_index()<5-stash_penny:
			penny.modulate = Color(.4,.4,.4,.4)
		else:
			penny.modulate = Color(.9,.9,.9)

func show_gold_reduction(val):
	$GoldReductionLabel.visible = (val>0)
	$GoldReductionLabel.text = "-"+str(val)

func on_click():
	if stash_gold>0 and CardData.TempGoldNode.gold<6:
		add_stash_gold(-1)
		CardData.TempGoldNode.add_gold(1)

func on_click_penny():
	add_stash_penny(1)
