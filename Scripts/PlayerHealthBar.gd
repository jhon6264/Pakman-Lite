extends TextureProgressBar

func _ready():
	value = max_value

func _on_life_changed(current: int, max_life: int) -> void:
	max_value = max_life
	value = current
