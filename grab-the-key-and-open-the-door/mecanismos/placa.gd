class_name Placa
extends Area2D
## Placa de presión: está activa mientras el jugador o un bloque empujable la pisan. No estorba al
## caminar.
##
## El origen de la escena está en la base, para colocarla justo sobre el suelo.

## Se emite con true cuando algo la pisa y con false cuando queda libre.
signal activacion_cambio(activo: bool)

## Ancho del dibujo, en píxeles.
const ANCHO := 14.0
## Alto del dibujo libre y pisada, en píxeles.
const ALTO_LIBRE := 3.0
const ALTO_PISADA := 1.0

## Color de la placa; conviene que sea el mismo de lo que activa.
@export var color := Color(0.6, 1.0, 0.8):
	set(valor):
		color = valor
		queue_redraw()

var _pisada := false


func _physics_process(_delta: float) -> void:
	var pisada_ahora := _hay_peso()
	if pisada_ahora == _pisada:
		return
	_pisada = pisada_ahora
	queue_redraw()
	activacion_cambio.emit(_pisada)


func _draw() -> void:
	var alto := ALTO_PISADA if _pisada else ALTO_LIBRE
	draw_rect(Rect2(-ANCHO / 2.0, -alto, ANCHO, alto), color)


func _hay_peso() -> bool:
	for cuerpo in get_overlapping_bodies():
		if cuerpo.is_in_group(CapaAlterna.GRUPO_OCUPANTES):
			return true
	return false
