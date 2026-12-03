extends CharacterBody2D

@export_group("Movimiento")
@export_range(0.0, 2000.0, 1.0, "or_greater", "suffix:px/s") var velocidad := 184.0
@export_range(0.0, 3000.0, 1.0, "or_greater", "suffix:px/s²") var gravedad := 945.0
@export_range(0.0, 2000.0, 1.0, "or_greater", "suffix:px/s") var fuerza_salto := 415.0
@export_range(0.0, 5000.0, 1.0, "or_greater", "suffix:px/s²") var aceleracion := 1850.0

var grace := 0.0
var jump_buffer := 0.0
var hurt_time := 0.0
var frozen := false
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var salto_audio: AudioStreamPlayer = $Salto


func _ready() -> void:
	sprite.play(&"idle")


func _physics_process(delta: float) -> void:
	if frozen:
		return
	grace = 0.09 if is_on_floor() else maxf(0, grace - delta)
	jump_buffer = 0.11 if Input.is_action_just_pressed(&"jump") else maxf(0, jump_buffer - delta)
	if not is_on_floor():
		velocity.y += gravedad * delta
	if grace > 0 and jump_buffer > 0:
		velocity.y = -fuerza_salto
		grace = 0
		jump_buffer = 0
		salto_audio.play()
	var direction := Input.get_axis(&"left", &"right")
	velocity.x = move_toward(velocity.x, direction * velocidad, aceleracion * delta)
	if direction != 0:
		sprite.flip_h = direction < 0
	move_and_slide()

	hurt_time = maxf(0, hurt_time - delta)
	if hurt_time > 0:
		sprite.modulate = Color(1, 0.83, 0.79) if int(hurt_time * 18) % 2 == 0 else Color.WHITE
		if hurt_time > 0.50:
			return
	else:
		sprite.modulate = Color.WHITE
	if not is_on_floor():
		sprite.play(&"jump" if velocity.y < 0 else &"fall")
	else:
		sprite.play(&"walk" if absf(velocity.x) > 10.0 else &"idle")


func hit(source_x: float, sonido_generico := true) -> void:
	hurt_time = 0.90
	velocity.x = -175.0 if source_x >= global_position.x else 175.0
	velocity.y = -135.0
	sprite.play(&"hurt")
	if sonido_generico:
		$Golpe.play()


func finish(animation: StringName) -> void:
	frozen = true
	sprite.modulate = Color.WHITE
	sprite.play(animation)
