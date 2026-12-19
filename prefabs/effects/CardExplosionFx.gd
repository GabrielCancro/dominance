extends Node2D

var pieces := 16
var force := 180.0
var duration := 0.45

func explode(rect: Vector2, color: Color = Color.white):
	for i in range(pieces):
		var shard = Polygon2D.new()
		
		var w = rand_range(5, 13)
		var h = rand_range(5, 15)
		
		shard.polygon = PoolVector2Array([
			Vector2(-w, -h),
			Vector2(w, -h * 0.4),
			Vector2(rand_range(-w, w), h)
		])
		
		shard.color = color.lightened(rand_range(-0.15, 0.2))
		
		# Posición inicial dentro de la carta
		shard.position = Vector2(
			rand_range(-rect.x / 2, rect.x / 2),
			rand_range(-rect.y / 2, rect.y / 2)
		)
		
		add_child(shard)
		
		# Dirección de explosión
		var dir = Vector2(
			rand_range(-1.0, 1.0),
			rand_range(-1.0, 1.0)
		).normalized()
		
		var distance = rand_range(force * 0.5, force)
		
		var tween = create_tween()
		tween.set_parallel(true)
		
		tween.tween_property(
			shard, "position",
			shard.position + dir * distance,
			duration
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		
		tween.tween_property(
			shard, "rotation",
			rand_range(-5.0, 5.0),
			duration
		)
		
		tween.tween_property(
			shard, "modulate:a",
			0.0,
			duration
		).set_delay(0.12)
		
		tween.tween_property(
			shard, "scale",
			Vector2.ZERO,
			duration
		)
		
	yield(get_tree().create_timer(duration+.1),"timeout")
	queue_free()
