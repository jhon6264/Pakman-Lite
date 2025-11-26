extends CanvasLayer

@onready var btn_restart: Button = $Control/VBoxContainer/objRestart
@onready var btn_main_menu: Button = $Control/VBoxContainer/objMainMenu
@onready var score_label: Label = $Control/HBoxContainer/ScoreLabel
@onready var time_label: Label = $Control/HBoxContainer/TimeLabel

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS  
	visible = false 

	btn_restart.focus_mode = Control.FOCUS_ALL
	btn_main_menu.focus_mode = Control.FOCUS_ALL

func show_game_over(coin_count: int, elapsed_time: float):
	# Show this UI and pause the game
	visible = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	# Format and display time
	var total_seconds = int(floor(elapsed_time))
	var minutes = total_seconds / 60.0
	var seconds = total_seconds % 60
	time_label.text = "%d:%02d" % [minutes, seconds]
	score_label.text = "%d" % coin_count

func _on_restart_pressed():
	var gm = get_tree().get_first_node_in_group("GameManager")
	if gm:
		SaveData.save_data(gm.coin_count, gm.elapsed_time)
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)  
	get_tree().reload_current_scene()

func _on_main_menu_pressed():
	var gm = get_tree().get_first_node_in_group("GameManager")
	if gm:
		SaveData.save_data(gm.coin_count, gm.elapsed_time)
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().change_scene_to_file("res://Scene/LoadingScreen2.tscn") 
