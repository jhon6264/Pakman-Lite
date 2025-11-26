extends Area3D
class_name BaseCollectable

signal collected(collectable: BaseCollectable)

func _ready():
	if not is_connected("body_entered", Callable(self, "_on_body_entered")):
		connect("body_entered", Callable(self, "_on_body_entered"))

func _on_body_entered(body):
	if body.is_in_group("Player"):
		emit_signal("collected")
		visible = false
		set_deferred("monitoring", false)
		print("Collectable collected!")

func play_spawn_animation():
	if has_method("_play_spawn_animation"):
		call_deferred("_play_spawn_animation")
