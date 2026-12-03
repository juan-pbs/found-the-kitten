extends Node

const LEVEL_COUNT := 8
const LIVES_PER_LEVEL := 7
const SAVE_PATH := "user://estrellas.cfg"
const AUDIO_PATH := "user://audio.cfg"
const MUSIC_BUS := &"Musica"
const EFFECTS_BUS := &"Efectos"
var best: Array[int] = []
var music_volume := 85.0
var effects_volume := 90.0


func _ready() -> void:
	var audio := ConfigFile.new()
	if audio.load(AUDIO_PATH) == OK:
		music_volume = clampf(float(audio.get_value("volumen", "musica", music_volume)), 0.0, 100.0)
		effects_volume = clampf(float(audio.get_value("volumen", "efectos", effects_volume)), 0.0, 100.0)
	set_music_volume(music_volume)
	set_effects_volume(effects_volume)
	best.resize(LEVEL_COUNT)
	best.fill(0)
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) == OK:
		for index in range(best.size()):
			best[index] = clampi(int(save.get_value("records", str(index), 0)), 0, LIVES_PER_LEVEL)


func set_music_volume(value: float) -> void:
	music_volume = value
	_set_bus_volume(MUSIC_BUS, value)


func set_effects_volume(value: float) -> void:
	effects_volume = value
	_set_bus_volume(EFFECTS_BUS, value)


func save_audio() -> void:
	var audio := ConfigFile.new()
	audio.set_value("volumen", "musica", music_volume)
	audio.set_value("volumen", "efectos", effects_volume)
	var result := audio.save(AUDIO_PATH)
	if result != OK:
		push_warning("No se pudo guardar el volumen: %s" % error_string(result))


func _set_bus_volume(bus: StringName, value: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, is_zero_approx(value))
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(0.001, value / 100.0)))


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


func reset_progress() -> Error:
	if FileAccess.file_exists(SAVE_PATH):
		var result := DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		if result != OK:
			return result
	best.fill(0)
	return OK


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
