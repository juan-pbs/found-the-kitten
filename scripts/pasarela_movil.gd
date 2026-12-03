extends AnimatableBody2D

@export var recorrido := Vector2(240, 0)
@export_range(0.1, 10.0, 0.1, "or_greater") var duracion := 4.0


func _ready() -> void:
	var origen := position
	var viaje := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_loops()
	viaje.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	viaje.tween_interval(0.55)
	viaje.tween_property(self, "position", origen + recorrido, duracion)
	viaje.tween_interval(0.55)
	viaje.tween_property(self, "position", origen, duracion)
