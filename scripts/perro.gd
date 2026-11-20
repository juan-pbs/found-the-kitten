extends "res://scripts/obstaculo.gd"

@export_range(1.0, 3.0, 0.05, "or_greater") var multiplicador_alerta := 1.75
@onready var zona_alerta: Area2D = $ZonaAlerta


func _patrol_speed() -> float:
	return speed * multiplicador_alerta if zona_alerta.has_overlapping_bodies() else speed
