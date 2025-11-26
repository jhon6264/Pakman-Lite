extends CanvasLayer

@onready var obj_resume: Button = $Control/VBoxContainer/objResume
@onready var obj_restart: Button = $Control/VBoxContainer/objRestart
@onready var obj_main_menu: Button = $Control/VBoxContainer/objMainMenu
@onready var PauseSound: AudioStreamPlayer2D = $Pause

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	# Allow keyboard/controller navigation
	obj_resume.focus_mode = Control.FOCUS_ALL
	obj_restart.focus_mode = Control.FOCUS_ALL
	obj_main_menu.focus_mode = Control.FOCUS_ALL


func show_game_pause():
	visible = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	PauseSound.play()

func hide_game_pause():
	visible = false
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _on_resume_pressed() -> void:
	hide_game_pause()

func _on_restart_pressed() -> void:
	hide_game_pause()
	await get_tree().process_frame 
	get_tree().reload_current_scene()

func _on_main_menu_pressed() -> void:
	var gm = get_tree().get_first_node_in_group("GameManager")
	if gm:
		SaveData.save_data(gm.coin_count, gm.elapsed_time)
	hide_game_pause()
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://Scene/LoadingScreen2.tscn")
