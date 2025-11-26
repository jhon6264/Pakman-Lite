extends Control

@export var trackedenemy: NodePath  # Set this to the specific enemy in the Inspector

@onready var enemy = get_node(trackedenemy)
@onready var bar = $ProgressBar
@onready var label: Label = $Label  # Only 1 label under this HealthBar scene

func _ready():
	if enemy and enemy.has_signal("health_changed"):
		enemy.health_changed.connect(_on_enemy_health_changed)

	if enemy and enemy.has_signal("respawn_countdown"):
		enemy.respawn_countdown.connect(_on_respawn_countdown)

func _on_enemy_health_changed(current: int, max_health: int):
	bar.max_value = max_health
	bar.value = current

func _on_respawn_countdown(seconds_left: int):
	label.text = "Respawning in %ds" % seconds_left

	if seconds_left == 1:
		await get_tree().create_timer(1).timeout
		label.text = ""
