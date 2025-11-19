extends Button


@export var hover_scale: Vector2 = Vector2(0.09, 0.09)
@export var pressed_scale: Vector2 = Vector2(0.08, 0.08)

var tween: Tween

func _ready():
	# Sinyal
	mouse_entered.connect(_on_hover)
	mouse_exited.connect(_on_exit)
	pressed.connect(_on_pressed)
	button_up.connect(_on_release)

func _on_hover():
	
	_play_scale(hover_scale)
	pivot_offset = Vector2(-5, -5)

func _on_exit():
	pivot_offset = Vector2(0, 0)
	_play_scale(Vector2(0.08 , 0.08))
	

func _on_pressed():
	_play_scale(pressed_scale)

func _on_release():
	_play_scale(hover_scale)

func _play_scale(target: Vector2):
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "scale", target, 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
