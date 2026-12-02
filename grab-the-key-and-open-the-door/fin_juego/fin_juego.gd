extends Control
## Pantalla de fin del juego. La muestra el gestor de niveles al cruzar la puerta del último
## nivel (#24): Kip celebra en la cima junto a la puerta abierta, y se ven los niveles
## completados, el tiempo y los reintentos de la partida, los créditos y un botón para volver
## al menú.

## Cuadros de jugador/kip.png que usa Kip al celebrar.
const CUADRO_INACTIVO := 0
const CUADRO_SALTO := 4

## Cada cuántos cuadros de física (60 por segundo) suben los créditos un píxel; con 2 suben
## 30 píxeles por segundo. Siempre avanzan un píxel entero y con el mismo ritmo: si el paso
## dependiera del tiempo de cada cuadro, unos pasos tardarían un cuadro más que otros y los
## créditos temblarían.
@export_range(1, 10) var cuadros_por_pixel: int = 2
## Segundos que los créditos se quedan quietos al aparecer la pantalla, para leer los primeros
## renglones.
@export var espera_creditos: float = 2.0
## Altura de cada saltito de Kip, en píxeles.
@export var altura_salto_kip: float = 8.0
## Segundos que tarda Kip en subir en cada saltito; tarda lo mismo en bajar.
@export var subida_salto_kip: float = 0.2
## Segundos que Kip se queda en el suelo entre un saltito y otro.
@export var pausa_salto_kip: float = 0.3

var _espera := 0.0
## Cuadros de física desde que los créditos subieron el último píxel.
var _cuadros := 0

@onready var _niveles: Label = $Datos/Niveles
@onready var _tiempo: Label = $Datos/Tiempo
@onready var _reintentos: Label = $Datos/Reintentos
@onready var _marco_creditos: Control = $Creditos
@onready var _texto_creditos: RichTextLabel = $Creditos/Texto
@onready var _kip: Sprite2D = $Kip
@onready var _boton_volver: Button = $BotonVolver


func _ready() -> void:
	# La música viene sonando desde el último nivel y sigue igual (autoload Musica).
	_niveles.text = (
		"%d / %d NIVELES" % [GestorNiveles.NIVELES.size(), GestorNiveles.TOTAL_NIVELES]
	)
	_tiempo.text = "TIEMPO: %s" % _formatear_tiempo(GestorNiveles.tiempo_partida())
	_reintentos.text = "REINTENTOS: %d" % GestorNiveles.reintentos
	_boton_volver.pressed.connect(GestorNiveles.ir_al_menu)
	_espera = espera_creditos
	_celebrar()


func _physics_process(delta: float) -> void:
	if _espera > 0.0:
		_espera -= delta
		return
	_cuadros += 1
	if _cuadros < cuadros_por_pixel:
		return
	_cuadros = 0
	# Los créditos suben solos. Cuando el último renglón sale por arriba del marco, vuelven a
	# entrar por abajo.
	_texto_creditos.position.y -= 1.0
	if _texto_creditos.position.y < -_texto_creditos.size.y:
		_texto_creditos.position.y = _marco_creditos.size.y


## Escribe los segundos como m:ss, o como h:mm:ss desde una hora. Los segundos se truncan.
func _formatear_tiempo(segundos: float) -> String:
	var total := floori(segundos)
	var horas := floori(total / 3600.0)
	var minutos := floori(total / 60.0) % 60
	var resto := total % 60
	if horas > 0:
		return "%d:%02d:%02d" % [horas, minutos, resto]
	return "%d:%02d" % [minutos, resto]


## Kip da saltitos en su lugar, con los brazos arriba mientras está en el aire (storyboard,
## escena 10).
func _celebrar() -> void:
	var suelo := _kip.position.y
	var saltos := create_tween().set_loops()
	saltos.tween_callback(_kip.set_frame.bind(CUADRO_SALTO))
	(
		saltos
		. tween_property(_kip, "position:y", suelo - altura_salto_kip, subida_salto_kip)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_OUT)
	)
	(
		saltos
		. tween_property(_kip, "position:y", suelo, subida_salto_kip)
		. set_trans(Tween.TRANS_QUAD)
		. set_ease(Tween.EASE_IN)
	)
	saltos.tween_callback(_kip.set_frame.bind(CUADRO_INACTIVO))
	saltos.tween_interval(pausa_salto_kip)
