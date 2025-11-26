extends Control
var Page1 = load("res://Tutorial/HowToControl.tscn")
var Page2 = load("res://Tutorial/HowToControl2.tscn")
var Page3 = load("res://Tutorial/HowToControl3.tscn")
var Page4 = load("res://Tutorial/HowToControl4.tscn")
var MainMenu = load("res://Scene/MainMenu.tscn")

func _on_page_1_pressed() -> void:
	get_tree().change_scene_to_packed(Page1)


func _on_page_2_pressed() -> void:
	get_tree().change_scene_to_packed(Page2)


func _on_page_3_pressed() -> void:
	get_tree().change_scene_to_packed(Page3)


func _on_page_4_pressed() -> void:
	get_tree().change_scene_to_packed(Page4)


func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_packed(MainMenu)
