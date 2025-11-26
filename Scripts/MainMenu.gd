extends Node2D

@onready var hightime: Label = $CanvasLayer/HighTime
@onready var highscore: Label = $CanvasLayer/HighScore
@onready var MainMenuBGM: AudioStreamPlayer = $BGM
@onready var tutorial_prompt: CanvasLayer = $TutorialPrompt

func _ready():
	if SaveData.highscore_coins == 0 and not SaveData.tutorial_skipped:
		tutorial_prompt.show()
	else:
		tutorial_prompt.hide()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	update_highscore_label()
	update_highscore_time_label()
	MainMenuBGM.play()
	MainMenuBGM.finished.connect(objBGMRestart)

func objBGMRestart():
	MainMenuBGM.play()

func update_highscore_label():
	highscore.text = str(SaveData.highscore_coins)

func update_highscore_time_label():
	var total_seconds = int(floor(SaveData.highscore_time))
	var minutes = total_seconds / 60.0
	var seconds = total_seconds % 60
	hightime.text = "%d:%02d" % [minutes, seconds]

func _on_start_pressed() -> void:
	var objGame = load("res://Scene/LoadingScreen.tscn")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	get_tree().change_scene_to_packed(objGame) 

func _on_how_to_play_pressed() -> void:
	var HowtoControl = load("res://Tutorial/HowToControl.tscn")
	get_tree().change_scene_to_packed(HowtoControl)

func _on_about_pressed() -> void:
	var objAboutTheGame = load("res://Scene/AboutTheGame.tscn")
	get_tree().change_scene_to_packed(objAboutTheGame)

func _on_reset_pressed() -> void:
	SaveData.reset_data()
	update_highscore_label()
	update_highscore_time_label()

func _on_exit_pressed() -> void:
	var gm = get_tree().get_first_node_in_group("GameManager")
	if gm:
		SaveData.save_data(gm.coin_count, gm.elapsed_time)
	get_tree().quit()
