extends BaseCollectable

func _play_spawn_animation():
	var anim_player = get_node("Coin/AnimationPlayer")
	if anim_player and anim_player.has_animation("Moving"):
		anim_player.play("Moving")
		
