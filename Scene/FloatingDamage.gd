extends Node3D

@onready var label = $DamageText
@onready var animation_player = $DamageText/AnimationPlayer


func show_damage(amount: int):
	label.text = str(amount)
	animation_player.play("FloatAndFade")
	await animation_player.animation_finished
	queue_free()
