extends AnimatedSprite2D

func _ready():
	stop()
	frame = 0

	var altura_original = position.y
	var tween = create_tween().set_loops()

	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	tween.tween_property(self, "position:y", altura_original - 0.10, 0.9)
	tween.tween_property(self, "position:y", altura_original, 0.9)
