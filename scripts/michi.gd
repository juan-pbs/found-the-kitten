extends Area2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	sprite.play(&"wait")


func rescue() -> void:
	sprite.play(&"rescue")
	$Maullido.play()
