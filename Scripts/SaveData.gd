extends Node

var highscore_coins: int = 0
var highscore_time: float = 0.0
var tutorial_skipped : bool = false
const SAVE_PATH := "user://save_data.save"

func _ready():
	load_data()

func save_data(current_coins: int, current_time: float):
	var updated := false

	if current_coins > highscore_coins:
		highscore_coins = current_coins
		updated = true

	if current_time > highscore_time:
		highscore_time = current_time
		updated = true

	if updated or tutorial_skipped:
		var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		file.store_32(highscore_coins)
		file.store_float(highscore_time)
		file.store_8(tutorial_skipped)  # store bool as 1 byte
		file.close()


func load_data():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		highscore_coins = file.get_32()
		highscore_time = file.get_float()
		if file.get_length() > file.get_position():  # Check if bool exists
			tutorial_skipped = file.get_8()
		file.close()


func reset_data():
	highscore_coins = 0
	highscore_time = 0.0
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_32(highscore_coins)
	file.store_float(highscore_time)
	file.close()
	
func reset_tutorial():
	tutorial_skipped = false


	var coins = highscore_coins
	var time = highscore_time

	if FileAccess.file_exists(SAVE_PATH):
		var file_read = FileAccess.open(SAVE_PATH, FileAccess.READ)
		coins = file_read.get_32()
		time = file_read.get_float()
		file_read.close()


	var file_write = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file_write.store_32(coins)
	file_write.store_float(time)
	file_write.store_8(tutorial_skipped)
	file_write.close()


	highscore_coins = coins
	highscore_time = time
