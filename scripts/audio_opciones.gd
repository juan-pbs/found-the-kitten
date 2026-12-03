extends AcceptDialog

var cambios := false
@onready var musica: HSlider = %Musica
@onready var efectos: HSlider = %Efectos
@onready var espera: Timer = $Espera
@onready var muestra: AudioStreamPlayer = $Muestra


func _ready() -> void:
	musica.value_changed.connect(_cambiar_musica)
	efectos.value_changed.connect(_cambiar_efectos)
	visibility_changed.connect(_al_cambiar_visibilidad)
	espera.timeout.connect(muestra.play)


func _al_cambiar_visibilidad() -> void:
	if visible:
		musica.set_value_no_signal(Game.music_volume)
		efectos.set_value_no_signal(Game.effects_volume)
		%ValorMusica.text = "%d%%" % Game.music_volume
		%ValorEfectos.text = "%d%%" % Game.effects_volume
		musica.grab_focus()
	elif cambios:
		espera.stop()
		muestra.stop()
		Game.save_audio()
		cambios = false


func _cambiar_musica(valor: float) -> void:
	Game.set_music_volume(valor)
	%ValorMusica.text = "%d%%" % valor
	cambios = true


func _cambiar_efectos(valor: float) -> void:
	Game.set_effects_volume(valor)
	%ValorEfectos.text = "%d%%" % valor
	cambios = true
	espera.start()
