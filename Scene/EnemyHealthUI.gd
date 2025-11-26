extends CanvasLayer

@onready var potestas: CharacterBody3D = $"../Enemies/PotestasEnemy"
@onready var constantino: CharacterBody3D = $"../Enemies/ConstantinoEnemy"
@onready var arellano: CharacterBody3D = $"../Enemies/ArellanoEnemy"
@onready var jhyzie: CharacterBody3D = $"../Enemies/CanoEnemy"

@onready var potestas_bar : TextureProgressBar = $EnemyHealthBar_Potestas/ProgressBar
@onready var constantino_bar : TextureProgressBar = $EnemyHealthBar_Constantino/ProgressBar
@onready var jhyzie_bar : TextureProgressBar = $EnemyHealthBar_Jhyzie/ProgressBar
@onready var arellano_bar : TextureProgressBar = $EnemyHealthBar_Arellano/ProgressBar

func _ready():
	_connect_enemy_health(potestas, potestas_bar)
	_connect_enemy_health(constantino, constantino_bar)
	_connect_enemy_health(jhyzie, jhyzie_bar)
	_connect_enemy_health(arellano, arellano_bar)

func _connect_enemy_health(enemy: Node, bar: TextureProgressBar) -> void:
	if not enemy or not bar:
		return
	bar.max_value = enemy.max_health
	bar.value = enemy.current_health

	enemy.health_changed.connect(func(current: int, max_health: int):  # Renamed 'max' to 'max_health'
		if is_instance_valid(bar):
			bar.max_value = max_health  # Updated to 'max_health'
			bar.value = current
	)
