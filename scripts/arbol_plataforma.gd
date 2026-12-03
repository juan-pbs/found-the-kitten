@tool
extends StaticBody2D

enum Especie { JACARANDA, FRESNO, FLORIDO }

const PALETAS := [
	["#49335c", "#745187", "#9264aa", "#b67cc7", "#d396d9", "#edb9e8"],
	["#303f39", "#465844", "#637742", "#839852", "#a1af62", "#c3c879"],
	["#513942", "#78515a", "#a56b73", "#c88589", "#eaa49a", "#fbcabc"],
]
const COPA_ORIGEN := Vector2(-122, -44)
const COPA_TAMANO := Vector2i(122, 59)
const RAMAS := [Vector2(-61, 33), Vector2(0, 0), Vector2(62, 25)]
const ANCHOS := [68.0, 102.0, 68.0]

var textura_copa: Texture2D
var clave_copa := -1

@export var especie := Especie.JACARANDA
@export_range(60, 450, 1, "suffix:px") var altura_tronco := 170
@export_range(0, 3) var variante := 0
@export var ramas_adicionales := PackedVector2Array()


func _ready() -> void:
	if not Engine.is_editor_hint():
		for i in range(RAMAS.size()):
			_colision(RAMAS[i], ANCHOS[i])
		for rama in ramas_adicionales:
			_colision(rama, 72.0)


func _colision(rama: Vector2, ancho: float) -> void:
	var collider := CollisionShape2D.new()
	var forma := RectangleShape2D.new()
	forma.size = Vector2(ancho, 7)
	collider.shape = forma
	collider.position = rama + Vector2(0, 3.5)
	collider.one_way_collision = true
	collider.one_way_collision_margin = 3.0
	add_child(collider)


func _draw() -> void:
	var pie := float(altura_tronco)
	var corteza := Color("#634540")
	var luz := Color("#9a6951")
	draw_colored_polygon(PackedVector2Array([
		Vector2(-30, pie), Vector2(-16, pie - 9), Vector2(-11, 50),
		Vector2(-26, 18), Vector2(-15, 8), Vector2(4, 31), Vector2(27, 8),
		Vector2(38, 14), Vector2(12, 61), Vector2(17, pie - 9), Vector2(31, pie),
	]), corteza)
	draw_polyline(PackedVector2Array([Vector2(-9, pie - 6), Vector2(-5, 57),
		Vector2(-12, 39), Vector2(-24, 22)]), luz, 4)
	for i in range(0, int(pie) - 53, 24):
		var y := 59 + i
		draw_rect(Rect2(5, y, 3, 7), Color("#493537"))
	for i in range(RAMAS.size()):
		_rama(RAMAS[i], ANCHOS[i], corteza, luz)
	for rama in ramas_adicionales:
		_rama(rama, 72, corteza, luz)
	var clave := int(especie) * 4 + variante
	if clave_copa != clave:
		textura_copa = _pintar_copa()
		clave_copa = clave
	draw_texture_rect(textura_copa, Rect2(COPA_ORIGEN, Vector2(COPA_TAMANO) * 2.0), false)
	for i in range(RAMAS.size()):
		_canto(RAMAS[i], ANCHOS[i], luz)
	for rama in ramas_adicionales:
		_canto(rama, 72, luz)


func _rama(rama: Vector2, ancho: float, corteza: Color, luz: Color) -> void:
	if not is_zero_approx(rama.x):
		var union := rama + Vector2(-signf(rama.x) * (ancho * 0.22), 5)
		draw_line(Vector2(0, rama.y + 36), union, corteza, 11)
		draw_line(Vector2(0, rama.y + 30), union - Vector2(0, 3), luz, 3)
	draw_rect(Rect2(rama.x - ancho * 0.5, rama.y, ancho, 7), corteza)


func _canto(rama: Vector2, ancho: float, luz: Color) -> void:
	var x := rama.x - ancho * 0.5
	draw_rect(Rect2(x, rama.y, ancho, 3), luz)
	draw_rect(Rect2(x + 5, rama.y + 3, ancho - 10, 3), Color("#704c40"))
	draw_rect(Rect2(x + 11, rama.y + 2, 12, 2), Color("#c08a61"))
	for lado in [-1, 1]:
		var extremo: float = rama.x + lado * (ancho * 0.5 - 6.0)
		var hojas := Color(PALETAS[especie][3])
		draw_rect(Rect2(extremo - 6, rama.y - 3, 12, 5), hojas)
		draw_rect(Rect2(extremo - 3, rama.y - 6, 7, 3), hojas.lightened(0.15))


func _pintar_copa() -> Texture2D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 606 + variante * 57
	var grupos: Array[Rect2] = [
		Rect2(-87,-8,32,23), Rect2(-64,-21,35,28), Rect2(-37,-32,32,26),
		Rect2(-4,-43,36,29), Rect2(30,-32,36,28), Rect2(64,-19,34,25),
		Rect2(88,-2,29,25), Rect2(-79,16,34,21), Rect2(-43,21,38,25),
		Rect2(-7,11,39,28), Rect2(31,19,34,27), Rect2(70,22,34,24),
		Rect2(52,39,35,22), Rect2(12,41,42,27), Rect2(-36,43,38,20),
	]
	for i in range(grupos.size()):
		grupos[i].position.y += rng.randf_range(-4.0, 6.0)
	var paleta: Array[Color] = []
	for tono: String in PALETAS[especie]:
		paleta.append(Color(tono))
	var imagen := Image.create_empty(COPA_TAMANO.x, COPA_TAMANO.y, false, Image.FORMAT_RGBA8)
	for y in range(COPA_TAMANO.y):
		for x in range(COPA_TAMANO.x):
			var p := Vector2(x, y) * 2.0 + COPA_ORIGEN
			var mejor_capa := -1
			var ruido := 0.09 * sin(p.x * 0.39 + p.y * 0.14) + 0.09 * cos(p.y * 0.42 + p.x * 0.12)
			for grupo in grupos:
				var relativo := (p - grupo.position) / grupo.size
				var distancia := relativo.length_squared() + ruido
				if distancia >= 1.0:
					continue
				var capa := 0 if distancia > 0.91 else clampi(int(3.0 - relativo.y * 2.0 - distancia), 1, 4)
				mejor_capa = maxi(mejor_capa, capa)
			if mejor_capa < 0:
				continue
			var racimo := sin(p.x * 0.2 + p.y * 0.39) * cos(p.x * 0.33 - p.y * 0.18)
			if mejor_capa > 1 and rng.randf() < 0.10 + maxf(0.0, racimo) * 0.28:
				mejor_capa = clampi(mejor_capa + rng.randi_range(-1, 2), 1, 5)
			imagen.set_pixel(x, y, paleta[mejor_capa])
	return ImageTexture.create_from_image(imagen)
