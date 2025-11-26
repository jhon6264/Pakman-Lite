extends CanvasLayer
var MainMenu = load("res://Scene/MainMenu.tscn")
var Page1 = load("res://Tutorial/HowToControl.tscn")

func _on_no_pressed() -> void:
	SaveData.tutorial_skipped = true
	SaveData.save_data(SaveData.highscore_coins, SaveData.highscore_time)
	get_tree().change_scene_to_packed(Page1)


func _on_yes_pressed() -> void:
	SaveData.tutorial_skipped = true
	SaveData.save_data(SaveData.highscore_coins, SaveData.highscore_time)
	get_tree().change_scene_to_packed(MainMenu)
	
