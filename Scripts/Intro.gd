extends Control

@onready var logo: TextureRect = $Logo
@onready var progress_bar = $ProgressBar
@onready var animation_player = $AnimationPlayer
@onready var loadingtext: Label = $LoadingText
@onready var audio_player: AudioStreamPlayer2D = $IntroSound

var scene_path := "res://Scene/MainMenu.tscn"
var loading_progress := 0.0
var target_scene_resource: PackedScene = null
var is_scene_ready := false
var fade_in_duration: float = 3.0  
var fade_in_timer: float = 0.0
var start_volume: float = -80 
var end_volume: float = 20
var audio_faded_in := false 

func _ready():
	progress_bar.visible = false
	progress_bar.value = 0
	loadingtext.visible = false
	audio_player.volume_db = start_volume  
	audio_player.play()  
	animation_player.play("FadeInLogo")
	animation_player.animation_finished.connect(_on_animation_finished)

func _on_animation_finished(anim_name):
	if anim_name == "FadeInLogo":
		audio_faded_in = true

func _process(delta):
	if fade_in_timer < fade_in_duration:
		fade_in_timer += delta
		var t = fade_in_timer / fade_in_duration
		var current_volume = lerp(start_volume, end_volume, t)
		audio_player.volume_db = current_volume 

	if audio_faded_in and !audio_player.is_playing():
		progress_bar.visible = true
		loadingtext.visible = true
		ResourceLoader.load_threaded_request(scene_path)
		set_process(true)
		audio_faded_in = false  

	if progress_bar.visible and loading_progress < 100:
		loading_progress += delta * 20
		progress_bar.value = min(loading_progress, 100)
	else:
		if not is_scene_ready:
			var status = ResourceLoader.load_threaded_get_status(scene_path)
			if status == ResourceLoader.THREAD_LOAD_LOADED:
				target_scene_resource = ResourceLoader.load_threaded_get(scene_path)
				is_scene_ready = true
			elif status == ResourceLoader.THREAD_LOAD_FAILED:
				set_process(false)

		if is_scene_ready:
			is_scene_ready = false
			set_process(false)  

			await get_tree().create_timer(2.0).timeout
			get_tree().change_scene_to_packed(target_scene_resource)
