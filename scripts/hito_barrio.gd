@tool
extends Node2D

enum Tipo { PATIO, FUENTE, TINACO, INVERNADERO, CRUCE, CAMPANARIO }

@export var tipo := Tipo.PATIO


func _draw() -> void:
	match tipo:
		Tipo.PATIO:
			_patio()
		Tipo.FUENTE:
			_fuente()
		Tipo.TINACO:
			_tinaco()
		Tipo.INVERNADERO:
			_invernadero()
		Tipo.CRUCE:
			_cruce()
		Tipo.CAMPANARIO:
			_campanario()


func _patio() -> void:
	var madera := Color("#86624f")
	draw_rect(Rect2(-100, -95, 6, 95), madera)
	draw_rect(Rect2(94, -95, 6, 95), madera)
	draw_polyline(PackedVector2Array([Vector2(-95,-90),Vector2(-30,-82),
		Vector2(30,-82),Vector2(95,-90)]), Color("#cbb08b"), 2.0)
	var ropa := [Color("#efeac9"), Color("#c56a65"), Color("#719998"), Color("#e5a573")]
	for i in range(4):
		var x := -75.0 + i * 41
		var y := -85.0 + (5.0 if i in [1, 2] else 0.0)
		draw_rect(Rect2(x, y, 27 - i % 2 * 9, 26 + i % 2 * 7), ropa[i])
		draw_rect(Rect2(x + 2, y + 3, 2, 17), ropa[i].darkened(0.10))
		draw_rect(Rect2(x - 1, y - 3, 4, 6), Color("#ae7656"))


func _fuente() -> void:
	var piedra := Color("#b7a08b")
	var sombra := Color("#887165")
	draw_rect(Rect2(-76,-11,152,11), sombra)
	draw_rect(Rect2(-63,-22,126,11), piedra)
	draw_rect(Rect2(-49,-27,98,7), Color("#5f8f9e"))
	draw_rect(Rect2(-14,-56,28,31), sombra)
	draw_rect(Rect2(-9,-56,18,28), piedra)
	draw_rect(Rect2(-40,-62,80,8), piedra)
	draw_rect(Rect2(-32,-66,64,5), Color("#85c7ca"))
	draw_rect(Rect2(-5,-95,10,30), piedra)
	draw_rect(Rect2(-10,-93,20,5), sombra)
	draw_polyline(PackedVector2Array([Vector2(-2,-90),Vector2(-10,-93),Vector2(-22,-89),
		Vector2(-31,-77),Vector2(-34,-66)]), Color("#b7dbd7"), 2.0)
	draw_polyline(PackedVector2Array([Vector2(2,-90),Vector2(10,-93),Vector2(22,-89),
		Vector2(29,-80),Vector2(33,-66)]), Color("#86bfca"), 2.0)
	for lado in [-1, 1]:
		draw_line(Vector2(34 * lado,-59), Vector2(42 * lado,-27), Color("#8bbfc5aa"), 2.0)


func _tinaco() -> void:
	draw_rect(Rect2(-25,-7,50,7), Color("#7e675b"))
	draw_rect(Rect2(-31,-44,62,38), Color("#3c5054"))
	draw_rect(Rect2(-25,-43,7,33), Color("#718689"))
	draw_rect(Rect2(20,-44,7,38), Color("#333f47"))
	for y in [-37,-26,-16]:
		draw_rect(Rect2(-30,y,60,2), Color("#4e6667"))
	draw_rect(Rect2(-23,-50,46,6), Color("#46575b"))
	draw_rect(Rect2(-11,-54,23,5), Color("#658083"))
	draw_polyline(PackedVector2Array([Vector2(19,-8), Vector2(35,-8),
		Vector2(35,-32), Vector2(49,-32), Vector2(49,0)]), Color("#a59175"), 3.0)


func _invernadero() -> void:
	var silueta := PackedVector2Array([Vector2(-86,0),Vector2(-86,-63),Vector2(-43,-106),
		Vector2(40,-106),Vector2(86,-63),Vector2(86,0)])
	draw_colored_polygon(silueta, Color("#8fb4a6ba"))
	var estructura := Color("#596f63")
	draw_polyline(silueta, estructura, 5.0)
	draw_line(Vector2(-86,-63), Vector2(86,-63), estructura, 5.0)
	for x in [-58,-31,31,58]:
		draw_line(Vector2(x,-100 if absi(x) < 40 else -86), Vector2(x,0), estructura, 3.0)
	draw_rect(Rect2(-20,-57,40,57), Color("#647d6faa"))
	draw_rect(Rect2(-20,-57,40,57), estructura, false, 3.0)
	draw_rect(Rect2(10,-26,5,3), Color("#d9b48b"))
	draw_rect(Rect2(-87,-8,174,8), Color("#7f7565"))


func _cruce() -> void:
	draw_rect(Rect2(-140,-7,280,7), Color("#555e6d"))
	for x in range(-110, 120, 26):
		draw_rect(Rect2(x,-7,13,5), Color("#d6c1a1"))
	for x in [-131, 131]:
		draw_rect(Rect2(x,-51,5,48), Color("#4d4f5b"))
		draw_rect(Rect2(x-3,-57,11,18), Color("#454d55"))
		draw_rect(Rect2(x,-54,5,5), Color("#dc9d68"))


func _campanario() -> void:
	var barro := Color("#85565a")
	var moldura := Color("#c5927c")
	draw_rect(Rect2(-67,-7,134,7), barro)
	draw_rect(Rect2(-55,-76,14,70), barro)
	draw_rect(Rect2(41,-76,14,70), barro)
	draw_rect(Rect2(-53,-75,4,69), moldura)
	draw_rect(Rect2(41,-75,4,69), moldura)
	draw_colored_polygon(PackedVector2Array([Vector2(-67,-74),Vector2(0,-112),
		Vector2(69,-74),Vector2(60,-65),Vector2(-59,-65)]), Color("#aa696b"))
	for hilada in range(5):
		var y := -102.0 + hilada * 7
		var borde := 12.0 + hilada * 12
		draw_line(Vector2(-borde,y), Vector2(borde,y), Color("#7c4b56"), 2.0)
		for x in range(-int(borde) + hilada % 2 * 7, int(borde), 14):
			draw_rect(Rect2(x,y + 2,8,2), Color("#c37e79"))
	draw_rect(Rect2(-60,-67,120,5), barro)
	draw_rect(Rect2(-57,-66,114,1), moldura)
	for pilar in [-55,41]:
		for y in range(-55,-10,12):
			draw_rect(Rect2(pilar,y,14,2), Color("#6e4b53"))
			draw_rect(Rect2(pilar + 2,y + 2,7,1), Color("#b67f74"))
	draw_line(Vector2(-56,-73),Vector2(0,-103),moldura,3)
	draw_line(Vector2(0,-64),Vector2(0,-52),barro,4)
	draw_colored_polygon(PackedVector2Array([Vector2(-10,-53),Vector2(10,-53),Vector2(15,-33),
		Vector2(22,-28),Vector2(-22,-28),Vector2(-15,-34)]), Color("#bd8964"))
	draw_rect(Rect2(-7,-52,5,20), Color("#d3a17a"))
	draw_rect(Rect2(8,-42,6,10), Color("#9b685c"))
	draw_rect(Rect2(-18,-31,36,5), Color("#805750"))
	draw_rect(Rect2(-3,-28,6,7), Color("#805750"))
