extends Control

const PARADA := preload("res://scripts/parada_menu.gd")
const TEMA_NIVEL := preload("res://scripts/tema_nivel.gd")

@export var texto_bloqueado := "Bloqueado"
@export var texto_requisito := "Completa el nivel {nivel} con\nal menos {vidas} de {maximo} vidas."
@export var texto_record := "Récord: {estrellas}/{maximo} estrellas"
@export var texto_meta := "Meta: {vidas}/{maximo} vidas"

var nivel_seleccionado := 0
var paradas: Array[PARADA] = []
var temas: Array[Theme] = []
var transicion_vista: Tween
@onready var titulo: Label = $Ficha/Titulo
@onready var record: Label = $Ficha/Record
@onready var meta: Label = $Ficha/Meta
@onready var requisito: Label = $Ficha/Requisito
@onready var fondo: TextureRect = $Fondo
@onready var paisaje: TextureRect = $Ficha/Vista/Paisaje
@onready var michi: AnimatedSprite2D = $Ficha/Vista/Michi
@onready var jugar: Button = $Ficha/Jugar
@onready var texto_jugar := jugar.text
@onready var confirmar_reinicio: ConfirmationDialog = $ConfirmarReinicio


func _ready() -> void:
	var ultimo_disponible := 1
	for nivel in range(1, Game.LEVEL_COUNT + 1):
		var parada: PARADA = $Mapa/Niveles.get_node("Nivel%d" % nivel)
		var accesible := Game.unlocked(nivel)
		var completado := Game.best[nivel - 1] >= Game.lives_to_clear(nivel)
		parada.configurar(accesible, completado)
		parada.focus_entered.connect(_seleccionar.bind(nivel))
		parada.pressed.connect(_seleccionar.bind(nivel))
		paradas.append(parada)
		temas.append(TEMA_NIVEL.crear(parada.color_panel, parada.color_acento))
		if accesible:
			ultimo_disponible = nivel

	$Encabezado/Total.text = $Encabezado/Total.text.format({
		"estrellas": Game.total(), "maximo": Game.LEVEL_COUNT * Game.LIVES_PER_LEVEL
	})
	$Salir.pressed.connect(get_tree().quit)
	$Reiniciar.pressed.connect(_pedir_reinicio)
	$Volumen.pressed.connect($AudioOpciones.popup_centered)
	confirmar_reinicio.confirmed.connect(_reiniciar)
	jugar.pressed.connect(_jugar)
	_seleccionar(ultimo_disponible)
	paradas[ultimo_disponible - 1].grab_focus()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept") and not event.is_echo():
		if get_viewport().gui_get_focus_owner() is PARADA:
			get_viewport().set_input_as_handled()
			_jugar()


func _seleccionar(nivel: int) -> void:
	if nivel == nivel_seleccionado:
		return
	if nivel_seleccionado > 0:
		paradas[nivel_seleccionado - 1].theme_type_variation = &""
	nivel_seleccionado = nivel

	var parada := paradas[nivel - 1]
	var accesible := Game.unlocked(nivel)
	parada.theme_type_variation = &"BotonPrincipal"
	$Ficha.theme = temas[nivel - 1]
	titulo.text = parada.nombre_nivel
	fondo.texture = parada.paisaje
	paisaje.texture = parada.paisaje
	if transicion_vista:
		transicion_vista.kill()
	paisaje.modulate.a = 0.65
	transicion_vista = create_tween()
	transicion_vista.tween_property(paisaje, "modulate:a", 1.0, 0.22)
	michi.sprite_frames = parada.michi
	michi.play(&"wait")
	var piso: AtlasTexture = $Ficha/Vista/Pavimento.texture
	piso.region = Rect2(0, (nivel - 1) * 32, 32, 16)

	record.text = texto_record.format({
		"estrellas": Game.best[nivel - 1], "maximo": Game.LIVES_PER_LEVEL
	})
	meta.text = texto_meta.format({
		"vidas": Game.lives_to_clear(nivel), "maximo": Game.LIVES_PER_LEVEL
	})
	requisito.text = texto_requisito.format({
		"nivel": nivel - 1, "vidas": Game.lives_to_clear(nivel - 1), "maximo": Game.LIVES_PER_LEVEL
	})
	record.visible = accesible
	meta.visible = accesible
	requisito.visible = not accesible
	jugar.disabled = not accesible
	jugar.text = texto_jugar if accesible else texto_bloqueado


func _jugar() -> void:
	Game.go_to_level(nivel_seleccionado)


func _pedir_reinicio() -> void:
	confirmar_reinicio.popup_centered()
	confirmar_reinicio.get_cancel_button().grab_focus()


func _reiniciar() -> void:
	if Game.reset_progress() == OK:
		Game.go_to_menu()
	else:
		$ErrorReinicio.popup_centered()
