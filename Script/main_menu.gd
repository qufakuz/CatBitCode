extends Node2D
@onready var animation_menu: AnimationPlayer = $AnimationMenu
@onready var hot_to_play_fix_norev: Sprite2D = $HotToPlayFixNorev
@onready var play_btn: Button = $PlayBtn
@onready var quit_btn: Button = $QuitBtn
@onready var high_score_btn: Button = $HighScoreBtn
@onready var how_to_play_btn: Button = $HowToPlayBtn
@onready var high_score: Sprite2D = $HighScore
@onready var scoreLabel: Label = $HighScore/Label
@onready var sound_click: AnimationPlayer = $SoundClick
@onready var golden_cat: AnimatedSprite2D = $GoldenCat
@onready var objective: Label = $Objective
@onready var car_right: Sprite2D = $CarRight
@onready var cat_left: Sprite2D = $CatLeft
@onready var tiang: Sprite2D = $Tiang
@onready var karbit: Sprite2D = $Karbit


var data = SaveGame.loadScore()
func _ready() -> void:
	if GlobalVar.songIsPlay == true :
		MainMenuSong.play()
	
	checkTropi()
	

func checkTropi() :
	if data >= 100 :
		golden_cat.visible = true
		objective.visible = false
	else : 
		golden_cat.visible = false
		objective.visible = true

func _on_play_btn_pressed() -> void:
	MainMenuSong.volume_db = -80.0
	GlobalVar.songIsPlay = false
	sound_click.play("ClickSound")
	await get_tree().create_timer(0.1,false,true).timeout
	get_tree().change_scene_to_file("res://Scene/main_game.tscn")


func _on_how_to_play_btn_pressed() -> void:
	sound_click.play("ClickSound")
	karbit.visible = false
	tiang.visible = false
	objective.visible = false
	golden_cat.visible = false
	play_btn.visible = false
	quit_btn.visible = false
	high_score_btn.visible = false
	how_to_play_btn.visible = false
	animation_menu.play("HTP")



func _on_back_btn_pressed() -> void:
	sound_click.play("ClickSound")
	karbit.visible = true
	tiang.visible = true
	play_btn.visible = true
	quit_btn.visible = true
	high_score_btn.visible = true
	how_to_play_btn.visible = true
	hot_to_play_fix_norev.position = Vector2(604,850)
	checkTropi()
	




func _on_quit_btn_pressed() -> void:
	sound_click.play("ClickSound")
	get_tree().quit()


func _on_high_score_btn_pressed() -> void:
	sound_click.play("ClickSound")
	karbit.visible = false
	tiang.visible = false
	golden_cat.visible = false
	objective.visible = false
	play_btn.visible = false
	quit_btn.visible = false
	high_score_btn.visible = false
	how_to_play_btn.visible = false
	animation_menu.play("HighScore")
	scoreLabel.text = "Your High Score Is : " + str(int(data))
	



func _on_exit_high_score_btn_pressed() -> void:
	sound_click.play("ClickSound")
	karbit.visible = true
	tiang.visible = true
	play_btn.visible = true
	quit_btn.visible = true
	high_score_btn.visible = true
	how_to_play_btn.visible = true
	high_score.position = Vector2(604,-212)
	checkTropi()
