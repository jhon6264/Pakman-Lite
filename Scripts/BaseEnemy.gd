extends CharacterBody3D
class_name BaseEnemy

signal health_changed(current: int, max: int)
signal respawn_countdown(seconds_left: int)

@export var iHealth: int = 100
@export var fMoveSpeed: float = 0
@export var iDamage: int = 10

var bIsAlive := true
var max_health: int = 100
var current_health: int = 100
var original_position: Vector3  # Store original spawn position
var sScenePath: String
var parent_node: Node

var last_position: Vector3
var stuck_timer: float = 0.0
var stuck_threshold: float = 1.5
var avoiding: bool = false
var avoid_timer: float = 0.0
var avoid_duration: float = 1.0
var avoid_target: Vector3
var move_threshold: float = 0.1

@onready var evil_laugh: AudioStreamPlayer3D = $EvilLaugh
@export var evil_laugh_stream: AudioStream
var laugh_timer := 0.0
const LAUGH_INTERVAL := 30.0
const LAUGH_DISTANCE := 20.0
@onready var ball_sound: AudioStreamPlayer3D = $BallSound
var ball_timer = 0.0
var ball_interval = 0.4
@onready var objVisualModel: Node3D = objGetVisibleModel()
@onready var objAnimationPlayer: AnimationPlayer = objGetAnimationPlayer()
@onready var objAgent: NavigationAgent3D = $NavigationAgent3D
@onready var objHitbox: Area3D = $HitBox



func _ready():
	original_position = global_transform.origin
	last_position = original_position
	sScenePath = scene_file_path
	parent_node = get_parent()

	# Only set default values if child didn't override them
	if iHealth <= 0:
		iHealth = 100
	if fMoveSpeed <= 0:
		fMoveSpeed = 5.0
	if iDamage <= 0:
		iDamage = 10

	max_health = iHealth
	current_health = iHealth
	emit_signal("health_changed", current_health, max_health)





func _process(fDelta: float) -> void:
	if not bIsAlive:
		return

	var aPlayerList = get_tree().get_nodes_in_group("Player")
	if aPlayerList.is_empty():
		return

	var player = aPlayerList[0]

	if avoiding:
		avoid_timer += fDelta
		objAgent.set_target_position(avoid_target)

		if global_transform.origin.distance_to(avoid_target) < 0.5 or avoid_timer >= avoid_duration:
			avoiding = false
			avoid_timer = 0.0
	else:
		objAgent.set_target_position(player.global_transform.origin)

	objMoveTowards(objAgent.get_next_path_position(), fDelta)

	# === Stuck Detection ===
	var distance_moved = global_transform.origin.distance_to(last_position)
	if distance_moved < 0.05:
		stuck_timer += fDelta
		if stuck_timer > stuck_threshold and not avoiding:
			print("😤 Enemy stuck, trying to go around...")

			var random_offset = Vector3(
				randf_range(-4.0, 4.0),
				0,
				randf_range(-4.0, 4.0)
			)
			avoid_target = global_transform.origin + random_offset
			avoiding = true
			avoid_timer = 0.0
			stuck_timer = 0.0
	else:
		stuck_timer = 0.0

	last_position = global_transform.origin

#sound
	laugh_timer += fDelta

	var _Objplayer = get_tree().get_first_node_in_group("Player")
	if _Objplayer and laugh_timer >= LAUGH_INTERVAL:
		var distance = global_position.distance_to(player.global_position)

		if distance <= LAUGH_DISTANCE:
			if not evil_laugh.playing:
				evil_laugh.play()
				laugh_timer = 0.0
func is_chasing_player() -> bool:
	var player = get_tree().get_first_node_in_group("Player")
	return player != null  # or add a more complex chasing check if needed
	
# === Movement ===
func objMoveTowards(vTarget: Vector3, _fDelta: float) -> void:
	var vDirection = (vTarget - global_transform.origin).normalized()
	velocity = vDirection * fMoveSpeed

	ball_timer -= _fDelta
	if velocity.length() > 0.1:
		if ball_timer <= 0.0:
			ball_sound.play()
			ball_timer = ball_interval
	else:
		ball_sound.stop()
	move_and_slide()


	if objVisualModel:
		var vDirectionFlat = Vector3(vDirection.x, 0, vDirection.z).normalized()
		if vDirectionFlat.length() > 0.01:
			var vLookTarget = global_transform.origin + vDirectionFlat
			objVisualModel.look_at(vLookTarget, Vector3.UP)
		objApplyRollingRotation(vDirection)


	if velocity.length() > 0:
		objPlayRollAnimation()
	else:
		objPlayStopAnimation()

func objApplyRollingRotation(vDirection: Vector3) -> void:
	var fAngle = vDirection.angle_to(Vector3.FORWARD)
	if fAngle > 0.1:
		objVisualModel.rotation_degrees.y += fAngle * (fMoveSpeed / 2)

# === Animation ===
func objPlayRollAnimation():
	if objAnimationPlayer and (not objAnimationPlayer.is_playing() or objAnimationPlayer.current_animation != "Roll"):
		objAnimationPlayer.play("Roll")

func objPlayStopAnimation():
	if objAnimationPlayer and objAnimationPlayer.current_animation != "Stop":
		objAnimationPlayer.play("Stop")

# === Health System ===
func objGetDamage() -> int:
	return iDamage

func objSetDamage(iValue: int) -> void:
	iDamage = iValue


func objGetHealth() -> int:
	return iHealth

func objSetHealth(iValue: int) -> void:
	iHealth = iValue

func objGetMoveSpeed() -> float:
	return fMoveSpeed

func objSetMoveSpeed(fValue: float) -> void:
	fMoveSpeed = fValue

func objIsAlive() -> bool:
	return bIsAlive

func objTakeDamage(iAmount: int) -> void:
	current_health = max(current_health - iAmount, 0)
	emit_signal("health_changed", current_health, max_health)
	if current_health <= 0:
		objDie()

func objDie() -> void:
	if not bIsAlive:
		return

	bIsAlive = false
	emit_signal("health_changed", 0, max_health)

	# Disable logic and visuals
	visible = false
	set_physics_process(false)
	set_process(false)
	objHitbox.monitoring = false

	_start_respawn_countdown()

# === Damage to Player ===
func _on_Hitbox_body_entered(body: Node) -> void:
	if body.is_in_group("Player") and bIsAlive:
		if body.has_method("apply_damage"):
			body.apply_damage(objGetDamage()) # <== Don't forget the ()
			body.apply_knockback(global_position)
			print(iDamage)
			print(iHealth)
			print(fMoveSpeed)

# === Helpers ===
func objGetVisibleModel() -> Node3D:
	var aPaths = [
		"PotestasEnemy",
		"ConstantinoEnemy",
		"JhyieEnemy",
		"ArellanoEnemy"
	]
	for sName in aPaths:
		var objNode = get_node_or_null(sName)
		if objNode and objNode.visible:
			return objNode
	return null

func objGetAnimationPlayer() -> AnimationPlayer:
	var aPaths = [
		"PotestasEnemy",
		"ConstantinoEnemy",
		"JhyieEnemy",
		"ArellanoEnemy"
	]
	for sName in aPaths:
		var objNode = get_node_or_null(sName)
		if objNode and objNode.visible:
			var objAnim = objNode.get_node_or_null("AnimationPlayer")
			if objAnim and objAnim is AnimationPlayer:
				return objAnim
	return null

# === Damage from Player ===
func apply_damage(iAmount: int) -> void:
	if not bIsAlive:
		return
	print("Enemy hit! Took ", iAmount, " damage.")
	objTakeDamage(iAmount)
	
	var damage_text = preload("res://Scene/FloatingDamage.tscn").instantiate()
	get_parent().add_child(damage_text)
	damage_text.global_transform.origin = global_transform.origin + Vector3(0, 7, 0)
	damage_text.show_damage(iAmount)

# === Respawn Logic ===
# === Respawn Logic ===
func _start_respawn_countdown():
	_disable_collisions()

	var countdown = 10
	for i in range(countdown, 0, -1):
		emit_signal("respawn_countdown", i)
		await get_tree().create_timer(1.0).timeout

	# Respawn after countdown
	global_transform.origin = original_position
	current_health = max_health
	emit_signal("health_changed", current_health, max_health)
	bIsAlive = true
	visible = true
	set_physics_process(true)
	set_process(true)
	objHitbox.monitoring = true

	_enable_collisions()

	print("💀 Enemy respawned at original position!")

# === Collision Helper Methods ===
func _disable_collisions():
	for child in get_children():
		if child is CollisionShape3D:
			child.disabled = true
		elif child is CollisionObject3D:
			child.set_deferred("disabled", true)
		elif child.has_method("_disable_collisions"):
			child._disable_collisions() # just in case it's a substructure

func _enable_collisions():
	for child in get_children():
		if child is CollisionShape3D:
			child.disabled = false
		elif child is CollisionObject3D:
			child.set_deferred("disabled", false)
		elif child.has_method("_enable_collisions"):
			child._enable_collisions()
