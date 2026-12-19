extends Control

var ttl = 1
var imp

func set_damage(dam):
	$Label.text = "-"+str(dam)
	imp = Vector2(rand_range(-7,7),-15)

func _process(delta):
	ttl -= delta
	imp.y += delta*20
	rect_global_position += imp/30
	if ttl<=0: queue_free()
	modulate.a = min(1,ttl*2)
