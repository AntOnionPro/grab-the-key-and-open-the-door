class_name Fantasma
extends Node2D
## Fantasma del intento anterior: muestra por dónde fue el jugador y dónde perdió el último corazón,
## para que aprenda de ese error.
##
## Es solo visual: no tiene colisión ni activa, sostiene o mueve nada del nivel. Repite las
## posiciones una y otra vez, y entre vueltas se queda un momento donde recibió el golpe.
##
## Lo crea el jugador en todos los niveles, si la opción del menú está encendida. El intento se
## guarda en GestorNiveles, que no se reinicia al recargar el nivel.

## Segundos que se queda donde terminó el intento, con la pose de herido.
const PAUSA_FINAL := 1.0

## Jugador que se graba. Lo asigna el jugador antes de agregarlo al nivel.
var jugador: Jugador

## Intento que se está jugando.
var _grabacion := Grabacion.new()
var _grabando := true
## Intento que se reproduce, o null.
var _anterior: Grabacion = null
## Cuadro de _anterior que sigue.
var _cuadro := 0
## Segundos que faltan para volver a empezar.
var _pausa := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	# Después del jugador, para grabar cómo quedó en este fotograma.
	process_physics_priority = 1
	GestorNiveles.corazones_cambiaron.connect(_on_corazones_cambiaron)
	_anterior = GestorNiveles.grabacion
	visible = _anterior != null


func _physics_process(delta: float) -> void:
	if _grabando:
		_grabacion.agregar(jugador)
	if _anterior != null:
		_reproducir(delta)


func _reproducir(delta: float) -> void:
	if _pausa > 0.0:
		_pausa -= delta
		return

	global_position = _anterior.posiciones[_cuadro]
	_sprite.flip_h = _anterior.volteados[_cuadro]
	_sprite.play(_anterior.poses[_cuadro])
	_cuadro += 1
	if _cuadro == _anterior.total():
		_cuadro = 0
		_pausa = PAUSA_FINAL


## El jugador perdió un corazón: aquí termina el intento.
func _on_corazones_cambiaron(_cantidad: int) -> void:
	_grabando = false
	# El último cuadro es el momento del golpe, que es lo que más importa mostrar.
	_grabacion.agregar(jugador)
	GestorNiveles.grabacion = _grabacion
