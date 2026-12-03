class_name Grabacion
extends RefCounted
## Por dónde fue el jugador en un intento, un cuadro por cada fotograma de física. La graba y la
## reproduce el fantasma.

## Posición de los pies del jugador en cada cuadro.
var posiciones := PackedVector2Array()
## Animación en cada cuadro.
var poses: Array[StringName] = []
## Si miraba a la izquierda en cada cuadro.
var volteados: Array[bool] = []


func total() -> int:
	return posiciones.size()


func agregar(jugador: Jugador) -> void:
	var sprite := jugador.get_node("Sprite") as AnimatedSprite2D
	posiciones.append(jugador.global_position)
	poses.append(sprite.animation)
	volteados.append(sprite.flip_h)
