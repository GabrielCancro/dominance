extends Control

var map_position = Vector2(0,0)
var is_dead = false
var data
var hp_timer = 0
var have_attack = true

func _ready():
	$AnimationPlayer.play("Idle")
	$AnimationPlayer.seek( randf() )
	$UnitArea.connect("mouse_entered",self,"on_mouse_enter")
	$UnitArea.connect("mouse_exited",self,"on_mouse_exit")
	$Hpbar.visible = false

func _process(delta):
	if hp_timer>0: hp_timer -= delta
	$Hpbar.visible = (hp_timer>0)

func set_data(_data):
	data = _data.duplicate(true)
	$Image.texture = data.img
	update_hp()

func on_mouse_enter():
	UnitManager.show_unit_description(self)

func on_mouse_exit():
	UnitManager.hide_unit_description(self)

func damage(dam,plus_atk=0):
	dam += randi() % (plus_atk+1)
	data.hp -= dam
	Sounds.play_sound("hit1")
	Effects.float_damage_fx(dam, rect_global_position)
	Effects.shake(self,1,.3)
	Effects.colorization(self,Color(1,.2,.2,1))
	if data.hp<=0: 
		is_dead = true
		check_dead()
	update_hp(true)

func check_dead():
	if is_dead: 
		if Global.in_swap_attack: yield(get_tree().create_timer(1.5),"timeout")
		else: yield(get_tree().create_timer(.5),"timeout")
		get_node("/root/Game/Houses")._update_houses(false,1)
		Effects.disappear(self)
		CardData.update_cards_warnings()
		if data.team==2: get_node("/root/Game").check_win()

func update_hp(show=false):
	if show: hp_timer = 1.5
	for h in $Hpbar.get_children():
		h.visible = h.get_index()<data.hpm
		if h.get_index()<data.hp: h.modulate = Color(1,1,1)
		else: h.modulate = Color(.4,.5,.6)
#		if h.get_index()<data.hp: h.texture = load("res://assets/heart_m.png")
#		else: h.texture = load("res://assets/heart_slot_m.png")

func add_hp(val):
	data.hp += val
	if data.hp>data.hpm: data.hp = data.hpm
	update_hp(true)
