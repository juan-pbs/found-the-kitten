extends "res://scripts/obstaculo.gd"

@export_range(1.0, 3.0, 0.05, "or_greater") var multiplicador_alerta := 1.75
var tiempo_polvo := 0.0
var tiempo_ladrido := 0.0
@onready var zona_alerta: Area2D = $ZonaAlerta
@onready var carrera_audio: AudioStreamPlayer2D = $CarreraAudio


func _physics_process(delta: float) -> void:
	var anterior := position.x
	super._physics_process(delta)
	var paso := position.x - anterior
	tiempo_ladrido = maxf(0.0, tiempo_ladrido - delta)
	if is_zero_approx(paso) or not zona_alerta.has_overlapping_bodies():
		tiempo_polvo = 0.0
		return
	tiempo_polvo -= delta
	if tiempo_polvo <= 0.0:
		var rumbo := -signf(paso)
		EFECTO.emitir(get_parent(), global_position + Vector2(17.0 * rumbo, -2), EFECTO.Tipo.POLVO, rumbo)
		tiempo_polvo = 0.12
	if tiempo_ladrido <= 0.0:
		carrera_audio.play()
		tiempo_ladrido = 0.95


func _patrol_speed() -> float:
	return speed * multiplicador_alerta if zona_alerta.has_overlapping_bodies() else speed
