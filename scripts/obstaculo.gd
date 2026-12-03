extends Area2D

const EFECTO := preload("res://scripts/efecto_obstaculo.gd")

const TERRAIN_LAYER := 1
const HAZARD_LAYER := 4
const PLATFORM_LAYER := 8

@export var distance := 0.0
@export var speed := 65.0
@export var warning_time := 0.42
@export var efecto_contacto: EFECTO.Tipo = EFECTO.Tipo.AGUA
var start_x := 0.0
var direction := 1
var wait := 0.0
var sweep := RectangleShape2D.new()
var sweep_query := PhysicsShapeQueryParameters2D.new()
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: CollisionShape2D = $Golpe
@onready var impacto_audio := get_node_or_null("ImpactoAudio") as AudioStreamPlayer2D


func _ready() -> void:
	start_x = position.x
	sprite.play(&"rest")
	wait = warning_time
	if distance > 0:
		sweep_query.shape = sweep
		sweep_query.collision_mask = TERRAIN_LAYER | HAZARD_LAYER
		sweep_query.collide_with_areas = true
		sweep_query.exclude = [get_rid()]


func _physics_process(delta: float) -> void:
	if distance <= 0:
		return
	if wait > 0:
		wait -= delta
		return
	var target := start_x + distance if direction > 0 else start_x
	var patrol_speed := _patrol_speed()
	var next_x := move_toward(position.x, target, patrol_speed * delta)
	var step := next_x - position.x
	if not is_zero_approx(step):
		if _blocked(step):
			_turn()
			return
		sprite.speed_scale = patrol_speed / speed
		sprite.play(&"move")
		position.x = next_x
		force_update_transform()
	if is_equal_approx(position.x, target):
		_turn()


func reproducir_impacto(x_jugadora: float) -> bool:
	if impacto_audio == null:
		return false
	impacto_audio.play()
	var punto := Vector2(x_jugadora, hitbox.global_position.y)
	EFECTO.emitir(get_parent(), punto, efecto_contacto)
	return true


func _patrol_speed() -> float:
	return speed


func _blocked(step: float) -> bool:
	var world := get_world_2d().direct_space_state
	var bounds := hitbox.shape as RectangleShape2D
	var motion := to_global(Vector2(step, 0.0)) - global_position
	# Sweep the whole rectangle so even fast patrols respect thin walls and traps.
	var local_motion := hitbox.global_transform.basis_xform_inv(motion)
	sweep.size = bounds.size + Vector2(absf(local_motion.x), -1.0)
	sweep_query.transform = hitbox.global_transform.translated(motion * 0.5 + Vector2.UP * 0.5)
	if not world.intersect_shape(sweep_query, 1).is_empty():
		return true

	var front := hitbox.to_global(Vector2(signf(step) * (bounds.size.x * 0.5 - 2.0), bounds.size.y * 0.5))
	front += motion
	var floor_ray := PhysicsRayQueryParameters2D.create(front + Vector2.UP * 2.0,
		front + Vector2.DOWN * 4.0, TERRAIN_LAYER | PLATFORM_LAYER)
	return world.intersect_ray(floor_ray).is_empty()


func _turn() -> void:
	direction = -direction
	wait = warning_time
	sprite.flip_h = direction < 0
	sprite.speed_scale = 1.0
	sprite.play(&"rest")
