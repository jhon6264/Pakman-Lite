extends Control

@onready var progress_bar = $ProgressBar
@onready var tip_label = $Tips
@onready var loading_text_label = $LoadingText

var game_scene_path := "res://Scene/MainMenu.tscn"
var loading_progress := 0.0
var target_scene_resource: PackedScene = null
var is_scene_ready := false
var has_triggered_load := false

var tips = [
	"💡 Use potions to fight enemies for 15 seconds!",
	"💡 When the game leveled up — the enemues became faster!",
	"💡 Coins respawn every 3 seconds, keep collecting!",
	"💡 Press 'Right Mouse Button' to activate stored potions!",
	"💡 Avoid walls to keep your momentum going!"
]

var timer: Timer

func _ready():
	timer = Timer.new()
	add_child(timer)
	timer.wait_time = 3.0
	timer.autostart = false
	timer.connect("timeout", Callable(self, "_on_timer_timeout"))

	# Display the first tip
	_display_random_tip()
	progress_bar.value = 0
	progress_bar.visible = true
	loading_text_label.text = "Loading..." 
	
	ResourceLoader.load_threaded_request(game_scene_path)
	set_process(true)

func _process(delta):
	if loading_progress < 100:
		loading_progress += delta * 8
		progress_bar.value = min(loading_progress, 100)
	else:
		if not is_scene_ready:
			var status = ResourceLoader.load_threaded_get_status(game_scene_path)
			if status == ResourceLoader.THREAD_LOAD_LOADED:
				target_scene_resource = ResourceLoader.load_threaded_get(game_scene_path)
				is_scene_ready = true
			elif status == ResourceLoader.THREAD_LOAD_FAILED:
				push_error("❌ Failed to load the game scene.")
				set_process(false)

		if is_scene_ready and not has_triggered_load:
			has_triggered_load = true
			set_process(false)
			await get_tree().create_timer(2.0).timeout
			get_tree().change_scene_to_packed(target_scene_resource)

func _display_random_tip():
	tip_label.text = tips.pick_random()
	timer.start()

func _on_timer_timeout():
	_display_random_tip()  
