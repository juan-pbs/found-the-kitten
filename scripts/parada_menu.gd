extends Button

@export var nombre_nivel: String
@export var paisaje: Texture2D
@export var michi: SpriteFrames
@export var color_panel := Color("#886052")
@export var color_acento := Color("#efba87")


func configurar(accesible: bool, completado: bool) -> void:
	$Candado.visible = not accesible
	$Rescate.visible = accesible and completado
	tooltip_text = nombre_nivel if accesible else "%s · Bloqueado" % nombre_nivel
	accessibility_name = "Nivel %s · %s" % [text, tooltip_text]
