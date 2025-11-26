extends Node3D

@export var objCoinScene: PackedScene
@export var objPotionScene: PackedScene
@export var coinSpawnInterval: float = 3.0
@export var potionSpawnInterval: float = 20.0
@onready var highscore_label: Label = $"../CoinCanvasLayer/HighScoreLabel"
@onready var canvas_layer: CanvasLayer = $"../WarningLevel"
@onready var LevelUpPopUp: TextureRect = $"../WarningLevel/LevelUpPopUp"
@onready var anim_player: AnimationPlayer = $"../WarningLevel/AnimationPlayer"
@onready var coin_sound: AudioStreamPlayer2D = $CoinSound
@onready var warning_sound: AudioStreamPlayer2D = $WarningSound


var coin_count: int = 0
var elapsed_time: float = 0.0
var level_timer: float = 0.0
const LEVEL_UP_INTERVAL = 40.0 

@onready var current_time: Label = $"../CoinCanvasLayer/CurrentTime"
@onready var coin_label: Label = $"../CoinCanvasLayer/CoinLabel"
var coinSpawnPoints: Array = []
var potionSpawnPoints: Array = []
var activeCollectables: Dictionary = {}

func _ready():
	SaveData.load_data()
	canvas_layer.visible = false
	coinSpawnPoints = get_tree().get_nodes_in_group("MazeCoinSpawnPoints")
	potionSpawnPoints = get_tree().get_nodes_in_group("MazePotionSpawnPoints")
	
	_update_coin_label()
	_update_highscore_label()
	update_high_scores()
	
	await get_tree().create_timer(1.0).timeout

	_start_spawn_loop(objCoinScene, coinSpawnPoints, coinSpawnInterval)
	_start_spawn_loop(objPotionScene, potionSpawnPoints, potionSpawnInterval)

	set_process(true)

func _process(delta: float) -> void:
	elapsed_time += delta
	level_timer += delta
	update_current_time_label()

	if level_timer >= LEVEL_UP_INTERVAL:
		level_timer = 0.0
		_level_up_enemies()
		_trigger_level_up_warning()
		

func _start_spawn_loop(scene: PackedScene, all_spawns: Array, interval: float) -> void:
	spawn_loop(scene, all_spawns, interval)

func spawn_loop(scene: PackedScene, all_spawns: Array, interval: float) -> void:
	call_deferred("_spawn_loop", scene, all_spawns, interval)

func _spawn_loop(scene: PackedScene, all_spawns: Array, interval: float) -> void:
	await get_tree().create_timer(interval).timeout

	# Gather only unoccupied spawn points
	var available_spawns: Array = []
	for sp in all_spawns:
		if not activeCollectables.has(sp):
			available_spawns.append(sp)

	if available_spawns.is_empty():
		print("⏳ All spawn points occupied for %s" % scene.resource_path.get_file())
	else:
		var spawn_point = available_spawns.pick_random()
		var collectable = scene.instantiate()
		add_child(collectable)
		collectable.global_transform.origin = spawn_point.global_transform.origin
		collectable.visible = true
		collectable.monitoring = true

		if collectable.has_method("play_spawn_animation"):
			collectable.call_deferred("play_spawn_animation")

		activeCollectables[spawn_point] = collectable
		collectable.connect("collected", Callable(self, "_on_collectable_collected").bind(spawn_point))

		print("✅ Spawned %s at %s" % [scene.resource_path.get_file(), spawn_point.name])

	# Continue looping
	_spawn_loop(scene, all_spawns, interval)

func _on_collectable_collected(spawn_point: Node) -> void:
	if activeCollectables.has(spawn_point):
		var collectable = activeCollectables[spawn_point]
		if collectable:
			collectable.queue_free()
		activeCollectables.erase(spawn_point)

		# Check if it's a coin
		if collectable.is_in_group("GoldCoin"):
			coin_count += 1
			_update_coin_label()
			coin_sound.play()

func _trigger_level_up_warning():
	if anim_player and LevelUpPopUp:
		canvas_layer.visible = true
		anim_player.play("PopUpBlink")
		warning_sound.play()
	for enemy in get_tree().get_nodes_in_group("Enemies"):
		var evil_laugh = enemy.get_node("EvilLaugh")  # Path to EvilLaugh node
		evil_laugh.stop()

func _update_coin_label():
	if coin_label:
		coin_label.text = str(coin_count)
		_update_highscore_label()
		
func _update_highscore_label():
	if highscore_label:
		if coin_count > SaveData.highscore_coins:
			SaveData.highscore_coins = coin_count
			SaveData.save_data(coin_count, elapsed_time)  
			highscore_label.text = str(coin_count)
		else:
			highscore_label.text = str(SaveData.highscore_coins)


func update_current_time_label():
	var total_seconds = int(floor(elapsed_time))
	var minutes = total_seconds / 60.0
	var seconds = total_seconds % 60
	current_time.text = "%d:%02d" % [minutes, seconds]

func _level_up_enemies():
	var enemies = get_tree().get_nodes_in_group("Enemies")
	for enemy in enemies:
		if enemy.has_method("objGetMoveSpeed") and enemy.has_method("objSetMoveSpeed"):
			var new_speed = enemy.objGetMoveSpeed() + 1
			enemy.objSetMoveSpeed(new_speed)

		if enemy.has_method("objGetDamage") and enemy.has_method("objSetDamage"):
			var new_damage = enemy.objGetDamage() + 2
			enemy.objSetDamage(new_damage)

		if enemy.has_method("objGetHealth") and enemy.has_method("objSetHealth"):
			var new_health = enemy.objGetHealth() + 10
			enemy.objSetHealth(new_health)

	potionSpawnInterval = max(potionSpawnInterval - 1.0, 15.0)
	coinSpawnInterval = min(coinSpawnInterval + 2.0, 15.0)

	_start_spawn_loop(objCoinScene, coinSpawnPoints, coinSpawnInterval)
	_start_spawn_loop(objPotionScene, potionSpawnPoints, potionSpawnInterval)

	var player = get_tree().get_first_node_in_group("Player")
	if player and player.has_method("adjust_regen_timer"):
		player.adjust_regen_timer()

func update_high_scores():
	if coin_count > SaveData.highscore_coins:
		SaveData.highscore_coins = coin_count

	if elapsed_time > SaveData.highscore_time:
		SaveData.highscore_time = elapsed_time

	SaveData.save_data(coin_count, elapsed_time)
