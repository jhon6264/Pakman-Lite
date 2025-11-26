extends BaseCollectable
var potion_count: int = 1
func _ready():
	super._ready()
	if not is_connected("collected", Callable(self, "_on_collected")):
		connect("collected", Callable(self, "_on_collected"))

func _play_spawn_animation():
	var anim_player = get_node("Potion/AnimationPlayer")
	if anim_player and anim_player.has_animation("Float"):
		anim_player.play("Float")

func _on_collected():
	var player = get_tree().get_first_node_in_group("Player")
	if player and player.has_method("add_potion"):
		player.add_potion()
		
