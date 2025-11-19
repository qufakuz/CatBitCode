extends CharacterBody2D
@onready var bird_animation: AnimatedSprite2D = $BirdAnimation

var GRAVITY : int = 1000
const MAX_VEL : int = 600
var FLAP_SPEED : int = -500
const START_POS = Vector2(100,400)
var flying : bool = false
var falling : bool = false

func _ready() -> void:
	reset()

func reset() :
	flying = false
	falling = false
	position = START_POS
	set_rotation(0)

func _physics_process(delta: float) -> void:
	if flying or falling :
		velocity.y += delta * GRAVITY
		if velocity.y > MAX_VEL :
			velocity.y = MAX_VEL
		if flying : 
			set_rotation(deg_to_rad(velocity.y * 0.05))
			bird_animation.play()
		elif falling :
			set_rotation(PI/2)
			bird_animation.stop()
		move_and_collide(velocity * delta)
	else :
		bird_animation.stop()

func flap() : 
	velocity.y = FLAP_SPEED
