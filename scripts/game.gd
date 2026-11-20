extends Node

const LEVEL_COUNT := 8
const LIVES_PER_LEVEL := 7
const SAVE_PATH := "user://estrellas.cfg"
var best: Array[int] = []


func _ready() -> void:
	best.resize(LEVEL_COUNT)
	best.fill(0)
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		for index in range(best.size()):
			best[index] = clampi(int(save.get_value("records", str(index), 0)), 0, LIVES_PER_LEVEL)


func total() -> int:
	var stars := 0
	for score in best:
		stars += score
	return stars


func unlocked(level: int) -> bool:
	if level < 1 or level > LEVEL_COUNT:
		return false
	for index in range(level - 1):
		if best[index] < lives_to_clear(index + 1):
			return false
	return true


func lives_to_clear(level: int) -> int:
	return level if level < LEVEL_COUNT else 1


func record(level: int, stars: int) -> void:
	if stars > best[level - 1]:
		best[level - 1] = stars
		_save()


func _save() -> void:
	var save := ConfigFile.new()
	for index in range(best.size()):
		save.set_value("records", str(index), best[index])
	var result := save.save(SAVE_PATH)
	if result != OK:
		push_warning("No se pudo guardar el progreso: %s" % error_string(result))


func go_to_level(level: int) -> void:
	if unlocked(level):
		get_tree().paused = false
		get_tree().change_scene_to_file("res://nivel_%d.tscn" % level)


func go_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")
