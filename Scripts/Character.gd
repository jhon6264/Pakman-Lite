
extends CharacterBody3D

@export var dSpeed := 14.0
@export var dGravity := 40.0
@export var dMouseSensitivity := 0.003

@export var max_life := 100
var _current_life := max_life
@onready var objFlashLayer: AnimationPlayer = $"../DamageFlashLayer/AnimationPlayer"
signal life_changed(current: int, max: int)
signal potion_count_changed(new_count: int)
@onready var pause_menu: CanvasLayer = $"../GamePause"
@onready var objCam: Camera3D = $KennCharacter/Camera3D
@onready var objAnimation: AnimationPlayer = $KennCharacter/AnimationPlayer
@onready var health_bar: TextureProgressBar = $CanvasLayer/HealthBar
@onready var regen_timer: Timer = $RegenTimer
@onready var attack_timer: Timer = $AttackTimer
@onready var game_over: CanvasLayer = $"../GameOver"
@onready var potion_label: Label = $"../PotionCanvasLayer/PotionLabel"
@onready var potion_progress_bar: TextureProgressBar = $"../PotionCanvasLayer/TextureProgressBar"
@onready var reticle: TextureRect = $"../PotionCanvasLayer/Reticle"
@onready var objBGM: AudioStreamPlayer = $"../BGM"
@onready var potion_sound: AudioStreamPlayer2D = $PotionSound
@onready var potion_use: AudioStreamPlayer2D = $PotionUse

@onready var knock_back_sound: AudioStreamPlayer2D = $KnockBackSound
@onready var punch_sound: AudioStreamPlayer2D = $PunchSound


var objRotationX := 0.0
var bIsJumping: bool = false
var potion_count: int = 0
var is_fight_mode_active: bool = false
var fight_mode_duration: float = 15.0
var fight_mode_timer: float = 0.0
var is_fight_mode_activated_by_potion: bool = false
var is_attacking: bool = false


var knockback_force := 23.0
var is_knocked_back := false
var knockback_velocity := Vector3.ZERO
var knockback_timer := 0.03
@onready var objPlayerRun: AudioStreamPlayer = $Run


func _ready():
	objBGM.play()
	objBGM.finished.connect(objRestartBGM)
	add_to_group("Player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_current_life = max_life

	if health_bar:
		connect("life_changed", Callable(health_bar, "_on_life_changed"))
		emit_signal("life_changed", _current_life, max_life)

	if regen_timer:
		regen_timer.timeout.connect(_on_regen_timeout)
		regen_timer.wait_time = regen_interval
		regen_timer.start()

		
	if potion_label:
		connect("potion_count_changed", Callable(self, "_on_potion_count_changed"))
		emit_signal("potion_count_changed", potion_count)

	if reticle:
		reticle.visible = false

	if potion_progress_bar:
		potion_progress_bar.value = 0

	if attack_timer:
		attack_timer.timeout.connect(_on_AttackTimer_timeout)
	
func objRestartBGM():
	objBGM.play()
	
	
func _on_regen_timeout():
	if _current_life < max_life:
		heal(5)
		
var regen_interval := 20.0 
func adjust_regen_timer(new_interval: float = - 5.0):
	if new_interval > 0.0:
		regen_interval = new_interval
	else:
		regen_interval = max(regen_interval - 5.0, 5.0) # Lower but not below 5

	if regen_timer:
		regen_timer.wait_time = regen_interval
		regen_timer.start() # Restart it


func _input(event):
	if event is InputEventMouseMotion:
		objRotationX -= event.relative.y * dMouseSensitivity
		objRotationX = clamp(objRotationX, deg_to_rad(-90), deg_to_rad(90))
		objCam.rotation.x = objRotationX
		rotation.y -= event.relative.x * dMouseSensitivity


	if Input.is_action_just_pressed("FightMode"):
		if potion_count > 0 and not is_fight_mode_active:
			enable_fight_mode()
			
	if Input.is_action_just_pressed("Fight") and is_fight_mode_active:
		attack_enemy()
	
func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		if pause_menu:
			if get_tree().paused:
				pause_menu.hide_game_pause()  
			else:
				pause_menu.show_game_pause() 


func _physics_process(delta):
	handle_movement(delta)
	handle_fight_mode(delta)

	if is_knocked_back:
		velocity = knockback_velocity
		move_and_slide()
		knockback_timer -= delta
		if knockback_timer <= 0:
			is_knocked_back = false
			knockback_velocity = Vector3.ZERO


func apply_knockback(from_position: Vector3):
	var direction = (global_position - from_position).normalized()
	knockback_velocity = direction * knockback_force
	is_knocked_back = true
	knockback_timer = 0.2
	knock_back_sound.play()


var footstep_timer := 0.0  # <-- put this at the top of your script
var footstep_interval := 0.4  # how fast footsteps repeat (tweak as needed)

func handle_movement(delta):
	var input_dir = Vector3.ZERO
	if Input.is_action_pressed("MoveLeft"):
		input_dir.z -= 1
	if Input.is_action_pressed("MoveRight"):
		input_dir.z += 1
	if Input.is_action_pressed("MoveBackward"):
		input_dir.x -= 1
	if Input.is_action_pressed("MoveForward"):
		input_dir.x += 1

	input_dir = input_dir.normalized()
	var objDirection = (transform.basis * input_dir).normalized()

	if not is_on_floor():
		velocity.y -= dGravity * delta

	velocity.x = objDirection.x * dSpeed
	velocity.z = objDirection.z * dSpeed

	move_and_slide()

	# --- Footsteps and Animation Handling ---
	if is_on_floor() and not is_attacking:
		if velocity.length() > 0.1:
			objAnimation.play("Run")

			# Footstep sound logic
			footstep_timer -= delta
			if footstep_timer <= 0.0:
				objPlayerRun.play()
				footstep_timer = footstep_interval
		else:
			objAnimation.play("Stop")
			footstep_timer = 0.0
			objPlayerRun.stop()



# 🩸 Health System
func apply_damage(amount: int):
	_current_life = max(_current_life - amount, 0)
	emit_signal("life_changed", _current_life, max_life)
	

	if objFlashLayer:
		objFlashLayer.play("FlashBorders")
	if _current_life <= 0:
		die()

func heal(amount: int):
	_current_life = min(_current_life + amount, max_life)
	emit_signal("life_changed", _current_life, max_life)

func die():
	var gm = get_tree().get_first_node_in_group("GameManager")


	if gm:
		SaveData.save_data(gm.coin_count, gm.elapsed_time)

	if game_over:
		game_over.show_game_over(gm.coin_count, gm.elapsed_time)
		game_over.visible = true
		get_tree().paused = true
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


# 🧪 Potion Logic
func add_potion():
	if not is_fight_mode_active:
		potion_progress_bar.value = 100
	potion_count += 1
	potion_sound.play()
	emit_signal("potion_count_changed", potion_count)

func _on_potion_count_changed(new_count: int):
	if potion_label:
		potion_label.text = str(new_count)

# 🥊 Fight Mode
func enable_fight_mode():
	if potion_count > 0:
		potion_count -= 1
		potion_use.play()
		emit_signal("potion_count_changed", potion_count)

		is_fight_mode_active = true
		fight_mode_timer = fight_mode_duration
		potion_progress_bar.value = fight_mode_timer
		reticle.visible = true
		is_fight_mode_activated_by_potion = true
	else:
		print("You need a potion to activate fight mode!")

func disable_fight_mode():
	is_fight_mode_active = false
	fight_mode_timer = 0
	potion_progress_bar.value = 0
	reticle.visible = false
	is_fight_mode_activated_by_potion = false

	if potion_count > 0:
		potion_progress_bar.value = 100

func handle_fight_mode(delta):
	if is_fight_mode_active:
		fight_mode_timer -= delta
		potion_progress_bar.value = fight_mode_timer

		if fight_mode_timer <= 0:
			disable_fight_mode()

func attack_enemy():
	if is_attacking:
		return
	is_attacking = true
	objAnimation.play("Fight")
	attack_timer.start()

	# Raycast to detect enemy
	var ray = objCam.get_node("ReticleRay") as RayCast3D
	if ray.is_colliding():
		var target = ray.get_collider()
		if target and target.is_in_group("Enemies"):
			if target.has_method("apply_damage"):
				target.apply_damage(15)
				punch_sound.play()


func _on_AttackTimer_timeout():
	is_attacking = false
