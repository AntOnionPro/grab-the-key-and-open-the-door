extends Control
## Menú principal: título, botones para iniciar o salir, opción del fantasma y Kip corriendo de
## fondo.

@onready var _boton_iniciar: Button = $Botones/BotonIniciar
@onready var _boton_salir: Button = $Botones/BotonSalir
@onready var _boton_fantasma: Button = $BotonFantasma


func _ready() -> void:
	# La música empieza aquí. Si ya sonaba (por ejemplo, al volver de un nivel), sigue igual.
	Musica.reproducir()
	_boton_iniciar.pressed.connect(GestorNiveles.iniciar_partida)
	_boton_salir.pressed.connect(get_tree().quit)
	_boton_fantasma.pressed.connect(_on_boton_fantasma_pressed)
	_mostrar_fantasma()


func _mostrar_fantasma() -> void:
	_boton_fantasma.text = "FANTASMA: %s" % ("SÍ" if GestorNiveles.fantasma_activo else "NO")


func _on_boton_fantasma_pressed() -> void:
	GestorNiveles.cambiar_fantasma(not GestorNiveles.fantasma_activo)
	_mostrar_fantasma()
