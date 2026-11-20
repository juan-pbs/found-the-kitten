extends Node2D

const PAUSE_SCREEN := preload("res://escenas/pausa.tscn")
const VICTORY_SCREEN := preload("res://escenas/victoria.tscn")
const DEFEAT_SCREEN := preload("res://escenas/derrota.tscn")
const TEMA_NIVEL := preload("res://scripts/tema_nivel.gd")
const ART := preload("res://scripts/sprites.gd")
const HUD_ART := preload("res://assets/sprites/hud.png")
const WIN := preload("res://assets/audio/victoria.wav")
const LOSE := preload("res://assets/audio/derrota.wav")
const HUGS := [&"hug", &"hug_gray", &"hug_calico"]

enum State { PLAYING, PAUSED, COMPLETE, DEFEAT }

@export_range(1, 8) var number := 1
@export var nombre_nivel := "La vecindad"
@export_enum("Atigrado", "Gris", "Calicó") var tipo_michi := 0
@export_group("Interfaz")
@export var color_panel := Color("#886052")
@export var color_acento := Color("#efba87")

var lives := Game.LIVES_PER_LEVEL
var state := State.PLAYING
var overlay: Control
var focus_before_pause: Control
var hud_focus_before_overlay := Control.FOCUS_BEHAVIOR_INHERITED
@onready var player = $Nina
@onready var goal = $Michi
@onready var hud: Control = $HUD/Interfaz
@onready var pause_button: Button = $HUD/Interfaz/Pausa
@onready var hearts: Array[Node] = $HUD/Interfaz/Vidas/Corazones.get_children()
@onready var empty_heart: Texture2D = $HUD/Interfaz/Vidas/CorazonVacio.texture


func _ready() -> void:
	hud.theme = TEMA_NIVEL.crear(color_panel, color_acento)
	for hazard in $Obstaculos.get_children():
		hazard.body_entered.connect(_contact.bind(hazard))
	goal.body_entered.connect(_found)
	var title: Label = hud.get_node("Nivel/Titulo")
	title.text = title.text.replace("{nivel}", nombre_nivel)
	var target: Label = hud.get_node("Nivel/Objetivo")
	target.text = target.text.format({
		"vidas": Game.lives_to_clear(number), "maximo": Game.LIVES_PER_LEVEL
	})
	pause_button.pressed.connect(_pause)

	var hint: Panel = hud.get_node("Controles")
	if number == 1:
		var tween := hint.create_tween()
		tween.tween_interval(6.0)
		tween.tween_property(hint, "modulate:a", 0.0, 0.3)
		tween.tween_callback(hint.hide)
	else:
		hint.hide()


func _contact(body: Node2D, hazard: Area2D) -> void:
	if body != player or state != State.PLAYING or player.hurt_time > 0:
		return
	lives -= 1
	var icon := hearts[lives] as TextureRect
	icon.texture = empty_heart
	var tween := icon.create_tween()
	icon.pivot_offset = icon.size * 0.5
	tween.tween_property(icon, "scale", Vector2(1.38, 1.38), 0.10)
	tween.tween_property(icon, "scale", Vector2.ONE, 0.18)
	player.hit(hazard.global_position.x)
	_burst(player.position + Vector2(0, -42), 7)
	if lives == 0:
		state = State.DEFEAT
		player.finish(&"hurt")
		_play_result(LOSE)
		_result(false)


func _found(body: Node2D) -> void:
	if body != player or state != State.PLAYING:
		return
	state = State.COMPLETE
	player.position = goal.position + Vector2(-20, 0)
	player.sprite.flip_h = false
	player.finish(HUGS[tipo_michi])
	goal.rescue()
	_burst(goal.position + Vector2(-8, -38), 5)
	Game.record(number, lives)
	var tween := create_tween()
	tween.tween_interval(0.28)
	tween.tween_callback(goal.sprite.hide)
	tween.tween_interval(0.70)
	tween.tween_callback(_show_win)


func _show_win() -> void:
	_play_result(WIN)
	_result(true)


func _play_result(stream: AudioStreamWAV) -> void:
	$ResultadoAudio.stream = stream
	$ResultadoAudio.play()


func _burst(origin: Vector2, icon: int) -> void:
	for index in range(3):
		var particle := Sprite2D.new()
		particle.texture = ART.tile(HUD_ART, icon)
		particle.position = origin + Vector2(index * 9 - 9, index % 2 * -6)
		particle.scale = Vector2.ONE * (0.48 if index == 1 else 0.34)
		particle.z_index = 5
		add_child(particle)
		var tween := particle.create_tween().set_parallel()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
		tween.tween_property(particle, "position", particle.position + Vector2(index * 10 - 10, -23), 0.42)
		tween.tween_property(particle, "modulate:a", 0.0, 0.23).set_delay(0.19)
		tween.chain().tween_callback(particle.queue_free)


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	if event.physical_keycode != KEY_SPACE and event.keycode != KEY_SPACE:
		return
	# Keep the jump key from activating the focused pause controls.
	if state == State.PAUSED or (state == State.PLAYING and pause_button.has_focus()):
		get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"pause") or event.is_echo():
		return
	if state == State.PLAYING:
		_pause()
	elif state == State.PAUSED:
		_resume()
	get_viewport().set_input_as_handled()


func _pause() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	focus_before_pause = get_viewport().gui_get_focus_owner()
	overlay = PAUSE_SCREEN.instantiate()
	var title: Label = overlay.get_node("Tarjeta/Nivel")
	var resume: Button = overlay.get_node("Tarjeta/Continuar")
	title.text = title.text.replace("{nivel}", nombre_nivel)
	resume.pressed.connect(_resume)
	overlay.get_node("Tarjeta/Reiniciar").pressed.connect(_retry)
	overlay.get_node("Tarjeta/Menu").pressed.connect(Game.go_to_menu)
	_show_overlay()
	get_tree().paused = true
	resume.grab_focus()


func _resume() -> void:
	overlay.hide()
	overlay.queue_free()
	overlay = null
	hud.focus_behavior_recursive = hud_focus_before_overlay
	get_tree().paused = false
	state = State.PLAYING
	if is_instance_valid(focus_before_pause):
		focus_before_pause.grab_focus()


func _retry() -> void:
	get_tree().paused = false
	get_tree().call_deferred("reload_current_scene")


func _show_overlay() -> void:
	hud_focus_before_overlay = hud.focus_behavior_recursive
	hud.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	overlay.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_ENABLED
	overlay.theme = hud.theme
	hud.add_child(overlay)


func _result(won: bool) -> void:
	pause_button.hide()
	overlay = (VICTORY_SCREEN if won else DEFEAT_SCREEN).instantiate()
	var card := overlay.get_node("Tarjeta")
	var menu_button: Button = card.get_node("Menu")
	menu_button.pressed.connect(Game.go_to_menu)

	var action: Button
	if won:
		var remaining: Label = card.get_node("Vidas")
		remaining.text = remaining.text.format({"vidas": lives, "maximo": Game.LIVES_PER_LEVEL})
		var stars := card.get_node("Estrellas").get_children()
		for index in range(stars.size()):
			stars[index].visible = index < lives

		var next: Button = card.get_node("Siguiente")
		var repeat: Button = card.get_node("Repetir")
		var repeat_level: Button = card.get_node("RepetirNivel")
		var requirement: Label = card.get_node("Requisito")
		var has_next := number < Game.LEVEL_COUNT
		var target := Game.lives_to_clear(number)
		var met_target := lives >= target
		var can_advance := met_target and has_next and Game.unlocked(number + 1)
		next.visible = can_advance
		repeat.visible = can_advance
		repeat_level.visible = not can_advance
		requirement.visible = not met_target
		card.get_node("Final").visible = met_target and not has_next
		if requirement.visible:
			requirement.text = requirement.text.format({"vidas": target, "maximo": Game.LIVES_PER_LEVEL})
		next.pressed.connect(Game.go_to_level.bind(number + 1))
		repeat.pressed.connect(_retry)
		repeat_level.pressed.connect(_retry)
		action = next if can_advance else repeat_level
	else:
		action = card.get_node("Reintentar")
		action.pressed.connect(_retry)

	_show_overlay()
	if not won:
		action.disabled = true
		menu_button.disabled = true
		var animation: AnimationPlayer = overlay.get_node("Animacion")
		animation.play(&"game_over")
		animation.advance(0.0)
		await animation.animation_finished
		action.disabled = false
		menu_button.disabled = false
	action.grab_focus()
