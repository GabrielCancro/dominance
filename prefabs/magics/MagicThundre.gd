extends Control

signal end_magic

func _ready():
	visible = false

func start_magic(unit):
	yield(get_tree().create_timer(.3),"timeout")
	rect_position = unit.rect_position
	yield(get_tree().create_timer(.2),"timeout")
	visible = true
	$AnimatedSprite.frame = 0
	$AnimatedSprite.play("default")
	Sounds.play_sound("thundre1")
	Effects.shine(unit)
	Effects.shine(self)
	Effects.shake(self)
	yield(get_tree().create_timer(.6),"timeout")
	Effects.to_alpha(self,0)
	yield(get_tree().create_timer(.3),"timeout")
	var dm = 1
	if unit.data["hp"]>=8: dm = 4
	elif unit.data["hp"]>=6: dm = 3
	elif unit.data["hp"]>=3: dm = 2
	unit.damage(dm)
	yield(get_tree().create_timer(.6),"timeout")
	emit_signal("end_magic")
	queue_free()
