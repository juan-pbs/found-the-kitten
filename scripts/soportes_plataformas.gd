extends Node2D

# Tramos opacos al pie de cada textura. Dejan abiertos los huecos entre postes.
const BASES := {
	"tejado": [Vector2i(7, 121)],
	"balcon": [Vector2i(11, 117)],
	"terraza": [Vector2i(11, 117)],
	"jardinera-plataforma": [Vector2i(5, 103)],
	"pasarela-plataforma": [Vector2i(8, 16), Vector2i(144, 152)],
	"arco-plataforma": [Vector2i(9, 29), Vector2i(147, 167)],
	"toldo-plataforma": [Vector2i(11, 18), Vector2i(96, 103)],
}

const FACHADAS := {
	"tejado": [Color("#cb9f7c"), Color("#aa7c63"), Rect2(22, 24, 26, 37)],
	"balcon": [Color("#c7a687"), Color("#a98a70"), Rect2(20, 70, 32, 34)],
	"terraza": [Color("#ca9c77"), Color("#a77d63"), Rect2(20, 70, 32, 34)],
}

var terreno: TileMapLayer
var plataformas: Node2D
var suelo_por_columna: Dictionary[int, float] = {}
var lado_baldosa: Vector2


func preparar(pisos: TileMapLayer, grupo: Node2D, luz: Color) -> void:
	terreno = pisos
	plataformas = grupo
	z_index = -4
	modulate = luz
	plataformas.modulate = luz
	lado_baldosa = Vector2(terreno.tile_set.tile_size)
	for celda in terreno.get_used_cells():
		var alto := terreno.map_to_local(celda).y - lado_baldosa.y / 2.0
		suelo_por_columna[celda.x] = minf(suelo_por_columna.get(celda.x, INF), alto)


func _draw() -> void:
	for plataforma in plataformas.get_children():
		if plataforma.is_in_group(&"arboles_jugables"):
			continue
		if plataforma is AnimatableBody2D:
			_riel(plataforma.position, plataforma.recorrido)
			continue
		var arte := plataforma.get_node_or_null("Fachada") as Sprite2D
		if not arte:
			arte = plataforma.get_node("Estructura") as Sprite2D
		var textura := arte.texture
		var origen: Vector2 = plataforma.position + arte.position
		var familia := textura.resource_path.get_file().get_basename()
		var base: int = textura.get_height() - (4 if familia == "pasarela-plataforma" else 2)
		for franja: Vector2i in BASES[familia]:
			_prolongar(textura, origen, base, franja, familia)
		if FACHADAS.has(familia):
			_ventanas(textura, origen + Vector2(0, base), FACHADAS[familia][2])


func _prolongar(textura: Texture2D, origen: Vector2, base: int, franja: Vector2i, familia: String) -> void:
	var inicio := origen.x + franja.x
	var fin := origen.x + franja.y
	var alto := origen.y + base
	while inicio < fin:
		var columna := terreno.local_to_map(Vector2(inicio - terreno.position.x, 0)).x
		var borde := terreno.map_to_local(Vector2i(columna, 0)).x + terreno.position.x + lado_baldosa.x / 2.0
		var ancho := minf(fin, borde) - inicio
		var suelo := _suelo(columna)
		if suelo > alto:
			var frente := Rect2(inicio, alto, ancho, suelo - alto)
			if FACHADAS.has(familia):
				_muro(frente, FACHADAS[familia][0], FACHADAS[familia][1])
			else:
				_rellenar(textura, frente, inicio - origen.x, base)
		inicio += ancho


func _rellenar(textura: Texture2D, frente: Rect2, origen_x: float, base: int) -> void:
	var tramo := 0.0
	while tramo < frente.size.y:
		var alto := minf(8.0, frente.size.y - tramo)
		var tamano := Vector2(frente.size.x, alto)
		draw_texture_rect_region(textura, Rect2(frente.position + Vector2(0, tramo), tamano),
			Rect2(Vector2(origen_x, base - 8), tamano))
		tramo += alto


func _muro(frente: Rect2, estuco: Color, piedra: Color) -> void:
	draw_rect(frente, estuco)
	var origen := frente.position
	var ancho := frente.size.x
	var alto := frente.size.y
	for moldura in range(0, int(alto), 49):
		draw_rect(Rect2(origen + Vector2(0, moldura), Vector2(ancho, minf(5.0, alto - moldura))), piedra)
		draw_rect(Rect2(origen + Vector2(0, moldura), Vector2(ancho, 1)), Color("#ead0a8"))
	var base := minf(7.0, alto)
	draw_rect(Rect2(Vector2(origen.x, frente.end.y - base), Vector2(ancho, base)), piedra.darkened(0.12))


func _ventanas(textura: Texture2D, origen: Vector2, muestra: Rect2) -> void:
	var columnas := [origen.x + 29.0, origen.x + 84.0]
	for x: float in columnas:
		var y := origen.y + 9.0
		var ancho := 19.0
		var piso := minf(_suelo_en_x(x), _suelo_en_x(x + ancho))
		while y + 26.0 < piso - 5.0:
			draw_texture_rect_region(textura, Rect2(x, y, ancho, 26), muestra)
			y += 49.0


func _suelo_en_x(x: float) -> float:
	var columna := terreno.local_to_map(Vector2(x - terreno.position.x, 0)).x
	return _suelo(columna)


func _riel(inicio: Vector2, recorrido: Vector2) -> void:
	var y := inicio.y + 19.0
	var izquierda := minf(inicio.x, inicio.x + recorrido.x) - 70.0
	var derecha := maxf(inicio.x, inicio.x + recorrido.x) + 70.0
	var hierro := Color("#514c55")
	var luz := Color("#a99b91")
	for x in range(int(izquierda + 17.0), int(derecha), 120):
		var columna := terreno.local_to_map(Vector2(x - terreno.position.x, 0)).x
		var piso := _suelo(columna)
		if piso > y:
			draw_rect(Rect2(x, y, 9, piso - y), hierro)
			draw_rect(Rect2(x + 1, y, 2, piso - y), luz)
			draw_line(Vector2(x, y + 18), Vector2(x - 23, y), hierro, 4.0)
	draw_rect(Rect2(izquierda, y - 3, derecha - izquierda, 8), hierro)
	draw_rect(Rect2(izquierda, y - 2, derecha - izquierda, 2), luz)


func _suelo(columna: int) -> float:
	return suelo_por_columna.get(columna, 0.0) + terreno.position.y
