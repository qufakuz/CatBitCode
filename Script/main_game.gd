extends Node2D

@onready var cat: CharacterBody2D = $Cat
@onready var cloud: Sprite2D = $ParallaxBackground/ParallaxLayer/Cloud
@export var obstacleScene : PackedScene
@export var invisScene : PackedScene
@onready var obstacle_timer: Timer = $"Obstacle Timer"
@onready var limit_bottom: Area2D = $"Limit Bottom/Area2D"
@onready var score_label: Label = $"CanvasScore/Score Label"
@onready var RestartBtn: CanvasLayer = $Button
@onready var event_timer: Timer = $EventTimer
@onready var event_run: Timer = $EventTimer/EventRun
@onready var invis_timer: Timer = $EventTimer/InvisTimer
@onready var bird_animation: AnimatedSprite2D = $Cat/BirdAnimation
@onready var fog: Sprite2D = $AnimationFog/Fog
@onready var animation_fog: AnimationPlayer = $AnimationFog
@onready var camera_2d: Camera2D = $Camera2D
@onready var bird_collision: CollisionShape2D = $Cat/BirdCollision
@onready var parallax_background: ParallaxBackground = $ParallaxBackground
@onready var glitch: ColorRect = $Glitchlayer/ColorRect
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var randomEventImg: AnimatedSprite2D = $RandomEventLogo/AnimatedSprite2D
@onready var main_menuBtn: Button = $"PauseMenu/Main Menu"
@onready var resume: Button = $PauseMenu/Resume
@onready var sound_click: AnimationPlayer = $SoundClick
@onready var press_space: Label = $PressSpace





var gameRunning 
var limit : int = 4
var gameOver 
var scroll 
var score
var SCROLL_SPEED = 4
var screenSize : Vector2i
var groundHeight 
var obstacles : Array
var eventType :int 
var earlyEventTime :bool 
var OBSTACLE_DELAY = 100
const OBSTACLE_RANGE = 200

var invis :bool = false
var originalCol :Vector2 
var highScore = SaveGame.loadScore()

func _ready() -> void:
	event_timer.ignore_time_scale = true
	event_run.ignore_time_scale = true
	screenSize = get_window().size
	groundHeight = 0
	newGame()
	fog.modulate = Color(1,1,1,0.9)
	originalCol = bird_collision.position
	main_menuBtn.hide()
	randomEventImg.stop()
	press_space.visible = true
	
	

func newGame() :
	gameRunning = false
	gameOver = false
	earlyEventTime = true
	eventType = 0
	score = 0
	scroll = 0
	score_label.text = "Score : " + str(score)
	get_tree().call_group("obstacles","queue_free")
	obstacles.clear()
	spawnObstacle()
	cat.reset()
	RestartBtn.hide()
	main_menuBtn.hide()
	glitch.visible = false
	bird_collision.position = originalCol
	bird_animation.flip_v = false 
	camera_2d.scale.x = 1
	cat.GRAVITY = 1000
	cat.FLAP_SPEED = -500
	SCROLL_SPEED = 4
	cat.scale = Vector2(1 , 1)
	invis = false
	cat.set_collision_layer_value(1,true)
	Engine.time_scale = 1
	bird_animation.animation = "default"
	checkEvent()
	
	

func _input(event: InputEvent) -> void:
	if gameOver == false :
		if event.is_action_pressed("Space") :
			if earlyEventTime :
				event_timer.start()
				earlyEventTime = false
			if gameRunning == false :
				press_space.visible = false
				randomEventImg.play()
				start_game()
			else :
				if cat.flying :
					if eventType == 10 :
						await get_tree().create_timer(0.1,false,true).timeout
						sound_click.play("JumpSound")
						cat.flap()
						checkTop()
					else : 
						sound_click.play("JumpSound")
						cat.flap()
						checkTop()
		if event.is_action_pressed("esc") :
			get_tree().paused = true
			main_menuBtn.show()
			resume.show()
			

func start_game() :
	gameRunning = true
	cat.flying = true
	cat.flap()
	obstacle_timer.start()
	randomEvent()
	sound_click.play("SpinSound")


func _process(delta: float) -> void:
	if gameRunning :
		for obstacle in obstacles :
			obstacle.position.x -= SCROLL_SPEED

func _on_obstacle_timer_timeout() -> void:
	spawnObstacle()
	



func spawnObstacle() :
	var obstacle = obstacleScene.instantiate()
	obstacle.position.x = screenSize.x + OBSTACLE_DELAY
	obstacle.position.y = (screenSize.y - groundHeight)/2 + randi_range(-OBSTACLE_RANGE,OBSTACLE_RANGE)
	if invis == true :
		obstacle.hit.connect(scored)
	else :
		obstacle.hit.connect(cat_hit)
	obstacle.scored.connect(scored)
	add_child(obstacle)
	obstacles.append(obstacle)


func scored() :
	if eventType == 1:
		score += 2
		score_label.text = "Score : " + str(score)
	else : 
		score += 1
		score_label.text = "Score : " + str(score)

func checkTop() :
	if cat.position.y < 0 :
		cat.falling = true
		gameStop()

func gameStop() :
	obstacle_timer.stop()
	event_timer.stop()
	event_run.stop()
	cat.flying = false
	gameRunning = false
	gameOver = true
	RestartBtn.show()
	main_menuBtn.show()
	randomEventImg.stop()
	if highScore < score :
		SaveGame.saveScore(score)

func cat_hit() :
	sound_click.play("GetHitSound")
	cat.falling = true
	gameStop()
	



func _on_limit_bottom_hit() -> void:
	sound_click.play("GetHitSound")
	cat.falling = true
	gameStop()



func _on_button_restart() -> void:
	sound_click.play("ClickSound")
	press_space.visible = true
	newGame()
	earlyEventTime = true


func _on_event_timer_timeout() -> void:
	eventType = randi_range(1,15)
	checkEvent()
	print(str(eventType))
	print(str(eventType) + " Is Starting")
	sound_click.play("GetSpinSound")
	await get_tree().create_timer(5,false,true).timeout
	randomEvent()
	sound_click.play("SpinSound2sec")
	await get_tree().create_timer(4,false,true).timeout
	event_run.start()
	



func _on_event_run_timeout() -> void:
	print(str(eventType) + " Is end")
	
	event_timer.start()

func checkEvent() :
	if eventType == 1 :
		#randomEventImg.animation = "2x"
		randomEventImg.play("2x")
		await get_tree().create_timer(2,false,true).timeout
	if eventType == 2 :
		#randomEventImg.animation = "SlowMode"
		randomEventImg.play("SlowMode")
		await get_tree().create_timer(2,false,true).timeout
		Engine.time_scale = 0.5
	elif eventType == 8 :
		#randomEventImg.animation = "BanyakPilar"
		randomEventImg.play("BanyakPilar")
		await get_tree().create_timer(2,false,true).timeout
		Engine.time_scale = 1.5
	else :
		Engine.time_scale = 1
	if eventType == 3 :
		#randomEventImg.animation = "Ghost"
		randomEventImg.play("Ghost")
		await get_tree().create_timer(2,false,true).timeout
		invis = true
		cat.set_collision_layer_value(1,false)
		invis_timer.start()
	else :
		invis = false
		cat.set_collision_layer_value(1,true)
		
		
		
	if eventType == 5 :
		#randomEventImg.animation = "BonusScore"
		randomEventImg.play("BonusScore")
		await get_tree().create_timer(2,false,true).timeout
		score += randi_range(5,20)
		score_label.text = "Score : " + str(score)
	else :
		pass
	if eventType == 6 :
		#randomEventImg.animation = "Size2x"
		randomEventImg.play("Size2x")
		await get_tree().create_timer(2,false,true).timeout
		cat.scale = Vector2(1.5 , 1.5)
	elif eventType == 7 :
		#randomEventImg.animation = "SizeHalf"
		randomEventImg.play("SizeHalf")
		await get_tree().create_timer(2,false,true).timeout
		cat.scale = Vector2(0.5 , 0.5)
	else :
		cat.scale = Vector2(1 , 1)
		
	if eventType == 9 :
		#randomEventImg.animation = "FastPipe"
		randomEventImg.play("FastPipe")
		await get_tree().create_timer(2,false,true).timeout
		SCROLL_SPEED = 6
	else :
		SCROLL_SPEED = 4
		
	if eventType == 10 :
		#randomEventImg.animation = "InputDelay"
		randomEventImg.play("InputDelay")
		await get_tree().create_timer(2,false,true).timeout
	if eventType == 12 :
		#randomEventImg.animation = "Fog"
		randomEventImg.play("Fog")
		await get_tree().create_timer(2,false,true).timeout
		camera_2d.scale.x = 1
		bird_collision.position = originalCol
		animation_fog.play("Fog-In")
		await get_tree().create_timer(6,false,true).timeout
		animation_fog.play("Fog-Out")
		
	if eventType == 13 :
		#randomEventImg.animation = "Mirror"
		randomEventImg.play("Mirror")
		await get_tree().create_timer(2,false,true).timeout
		bird_collision.position = originalCol - Vector2(0 , 45)
		bird_animation.flip_v = true 
		cat.GRAVITY = -1000
		cat.FLAP_SPEED = 500
		camera_2d.scale.x = -1
	elif  eventType == 4 :
		#randomEventImg.animation = "Gravity2x"
		randomEventImg.play("Gravity2x")
		await get_tree().create_timer(2,false,true).timeout
		cat.GRAVITY = 2000
	elif eventType == 11 :
		#randomEventImg.animation = "ReverseGravity"
		randomEventImg.play("ReverseGravity")
		await get_tree().create_timer(2,false,true).timeout
		bird_animation.flip_v = true 
		cat.GRAVITY = -1000
		cat.FLAP_SPEED = 500
	else : 
		bird_collision.position = originalCol
		bird_animation.flip_v = false 
		camera_2d.scale.x = 1
		cat.GRAVITY = 1000
		cat.FLAP_SPEED = -500
		
	if eventType == 14 :
		#randomEventImg.animation = "Glitch"
		randomEventImg.play("Glitch")
		await get_tree().create_timer(2,false,true).timeout
		
		glitch.visible = true
		
	else :
		glitch.visible = false
		
	if eventType == 15 :
		#randomEventImg.animation = "UIIAU"
		randomEventImg.play("UIIAU")
		await get_tree().create_timer(2,false,true).timeout
		sound_click.play("UIIAU")
		bird_animation.animation = "UIIAU"
		
	else :
		
		bird_animation.animation = "default"
		
	



func _on_invis_timer_timeout() -> void:
	cat.set_collision_layer_value(1,true)



func _on_resume_pressed() -> void:
	sound_click.play("ClickSound")
	get_tree().paused = false
	main_menuBtn.hide()
	resume.hide()

func randomEvent() :
	randomEventImg.animation = "RandomEvent"
	randomEventImg.play("RandomEvent")
	randomEventImg.speed_scale = 3.0
	await get_tree().create_timer(1,false,true).timeout
	randomEventImg.speed_scale = 2.5
	await get_tree().create_timer(1,false,true).timeout
	randomEventImg.speed_scale = 2.0
	await get_tree().create_timer(1,false,true).timeout
	randomEventImg.speed_scale = 1.5
	await get_tree().create_timer(1,false,true).timeout
	randomEventImg.speed_scale = 1.0



func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	sound_click.play("ClickSound")
	await get_tree().create_timer(0.1,false,true).timeout
	MainMenuSong.volume_db = 0
	
	get_tree().change_scene_to_file("res://Scene/main_menu.tscn")
