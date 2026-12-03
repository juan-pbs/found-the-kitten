extends Node2D

enum Tipo { AGUA, CHISPAS, ESPUMA, POLVO }

const COLORES := {
	Tipo.AGUA: [Color("#a3e7ff"), Color("#519ac8"), Color("#e5fbff")],
	Tipo.CHISPAS: [Color("#ffce59"), Color("#ff8653"), Color("#fff2b7")],
	Tipo.ESPUMA: [Color("#f6fcff"), Color("#a9e0e9"), Color("#75c0e2")],
	Tipo.POLVO: [Color("#dab58f"), Color("#e6c7a2"), Color("#aa856b")],
}

var tipo: Tipo
var edad := 0.0
var duracion := 0.46
var velocidades: Array[Vector2] = []


static func emitir(contenedor: Node2D, punto: Vector2, efecto: Tipo, rumbo := 1.0) -> void:
	var particulas := new()
	particulas.tipo = efecto
	particulas.process_mode = Node.PROCESS_MODE_PAUSABLE
	particulas.z_index = 4
	particulas.position = contenedor.to_local(punto)
	var cantidad := 4 if efecto == Tipo.POLVO else 9
	for i in range(cantidad):
		var horizontal := randf_range(-76.0, 76.0)
		var vertical := randf_range(-124.0, -56.0)
		if efecto == Tipo.POLVO:
			horizontal = rumbo * randf_range(25.0, 53.0)
			vertical = randf_range(-31.0, -14.0)
		particulas.velocidades.append(Vector2(horizontal, vertical))
	contenedor.add_child(particulas)


func _process(delta: float) -> void:
	edad += delta
	if edad >= duracion:
		queue_free()
	else:
		queue_redraw()


func _draw() -> void:
	var avance := edad / duracion
	var alpha := 1.0 - avance
	if tipo == Tipo.AGUA:
		var orilla := PackedVector2Array()
		for paso in range(17):
			var angulo := TAU * paso / 16.0
			orilla.append(Vector2(cos(angulo) * (5.0 + 25.0 * avance), sin(angulo) * (1.5 + 4.0 * avance)))
		draw_polyline(orilla, Color(0.63, 0.88, 1.0, alpha), 2.0)
	for i in range(velocidades.size()):
		var gravedad := 40.0 if tipo == Tipo.POLVO else 250.0
		var centro := (velocidades[i] * edad + Vector2.DOWN * gravedad * edad * edad).round()
		var color := Color(COLORES[tipo][i % 3], alpha)
		match tipo:
			Tipo.CHISPAS:
				draw_line(centro, centro + velocidades[i].normalized() * 6.0 * alpha, color, 2.0)
			Tipo.ESPUMA:
				draw_arc(centro, 2.0 + float(i % 3), 0.0, TAU, 10, color, 2.0)
			Tipo.POLVO:
				var lado := 3.0 + 4.0 * avance
				draw_rect(Rect2(centro, Vector2(lado, lado)), color)
			_:
				draw_rect(Rect2(centro, Vector2(3, 4)), color)
