extends RefCounted

const BASE := preload("res://assets/ui/tema-barrio.tres")


static func crear(color_panel: Color, acento: Color) -> Theme:
	var tema := BASE.duplicate() as Theme
	_colorear(tema, &"Panel", &"panel", color_panel)
	_colorear(tema, &"Button", &"normal", color_panel)
	_colorear(tema, &"Button", &"hover", color_panel.lerp(acento, 0.24))
	_colorear(tema, &"Button", &"pressed", color_panel.darkened(0.15))
	_colorear(tema, &"BotonPrincipal", &"normal", acento)
	_colorear(tema, &"BotonPrincipal", &"hover", acento.lightened(0.16))
	_colorear(tema, &"BotonPrincipal", &"pressed", acento.darkened(0.11))
	tema.set_color(&"font_color", &"Titulo", acento)
	tema.set_color(&"font_color", &"Detalle", acento.lightened(0.40))
	tema.set_color(&"icon_normal_color", &"Button", acento.lightened(0.25))

	var divisor := tema.get_stylebox(&"separator", &"HSeparator").duplicate() as StyleBoxLine
	divisor.color = Color(acento, 0.38)
	tema.set_stylebox(&"separator", &"HSeparator", divisor)
	return tema


static func _colorear(tema: Theme, tipo: StringName, estilo: StringName, color: Color) -> void:
	var marco := tema.get_stylebox(estilo, tipo).duplicate() as StyleBoxTexture
	marco.modulate_color = color
	tema.set_stylebox(estilo, tipo, marco)
