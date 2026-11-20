extends RefCounted

const INK := Color("#243231")
const CREAM := Color("#fff4db")
const GOLD := Color("#ffd56d")
const DARK := Color("#263f35")
const SOFT := Color("#dddfbc")


static func box(fill: Color, edge: Color, radius: int = 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(9)
	return style


static func panel(parent: Node, at: Vector2, dimensions: Vector2, fill: Color, edge: Color) -> Panel:
	var result := Panel.new()
	result.position = at
	result.size = dimensions
	result.add_theme_stylebox_override("panel", box(fill, edge))
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(result)
	return result


static func text(parent: Node, value: String, at: Vector2, pixels: int, color := CREAM) -> Label:
	var result := Label.new()
	result.text = value
	result.position = at
	result.add_theme_font_size_override("font_size", pixels)
	result.add_theme_color_override("font_color", color)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(result)
	return result


static func button(parent: Node, value: String, at: Vector2, dimensions: Vector2, action: Callable,
		primary := false) -> Button:
	var result := Button.new()
	result.text = value
	result.position = at
	result.custom_minimum_size = dimensions
	result.size = dimensions
	result.add_theme_font_size_override("font_size", 13)
	result.add_theme_color_override("font_color", INK if primary else CREAM)
	result.add_theme_color_override("font_focus_color", INK if primary else CREAM)
	result.add_theme_color_override("font_hover_color", INK)
	result.add_theme_color_override("font_pressed_color", INK)
	result.add_theme_color_override("font_disabled_color", Color("#cbc9b5"))
	result.add_theme_stylebox_override("normal", box(GOLD if primary else DARK, Color("#7d9b73"), 6))
	result.add_theme_stylebox_override("hover", box(Color("#ffe4a0"), GOLD, 6))
	result.add_theme_stylebox_override("pressed", box(Color("#efae5a"), GOLD, 6))
	result.add_theme_stylebox_override("disabled", box(Color("#4a5149"), Color("#737568"), 6))
	var focus := box(Color.TRANSPARENT, Color("#fff3b8"), 6)
	focus.set_border_width_all(2)
	result.add_theme_stylebox_override("focus", focus)
	result.pressed.connect(action)
	parent.add_child(result)
	return result


static func picture(parent: Node, texture: Texture2D, at: Vector2, dimensions: Vector2,
		stretch := TextureRect.STRETCH_KEEP_ASPECT_COVERED) -> TextureRect:
	var result := TextureRect.new()
	result.position = at
	result.size = dimensions
	result.texture = texture
	result.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	result.stretch_mode = stretch
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(result)
	return result
