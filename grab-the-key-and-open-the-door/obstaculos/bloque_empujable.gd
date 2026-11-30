class_name BloqueEmpujable
extends CharacterBody2D
## Bloque que el jugador empuja al caminar contra él. Solo se empuja, no se jala. Sirve de peso
## para las placas y de escalón.
##
## Choca con los obstáculos que hacen daño, así que no sirve para taparlos: además de la capa 1,
## su máscara incluye la capa física 2, donde cada obstáculo tiene un cuerpo sólido (Cuerpo). El
## jugador no choca con esa capa.
##
## El origen de la escena está en la base. La colisión mide 14 px de ancho y no 16: así cae solo en
## un hueco de un tile.

## Lado del dibujo, en píxeles.
const LADO := 16.0
const TEXTURA := preload("res://niveles/tiles.png")
## Dónde está el tile de tierra en la textura, en píxeles.
const REGION := Rect2(16.0, 0.0, LADO, LADO)
const COLOR_BORDE := Color(0.95, 0.85, 0.6)

## Velocidad al empujarlo, en píxeles por segundo.
@export var velocidad_empuje: float = 50.0
## Aceleración al caer, en píxeles por segundo al cuadrado.
@export var gravedad: float = 650.0
## Coordenada Y del nivel, en píxeles, a partir de la cual desaparece por caer al vacío.
@export var limite_caida: float = 212.0

## Hacia dónde lo empujan en este fotograma: -1, 0 o 1.
var _empuje := 0.0


func _ready() -> void:
	add_to_group(CapaAlterna.GRUPO_OCUPANTES)


func _physics_process(delta: float) -> void:
	if global_position.y > limite_caida:
		queue_free()
		return

	if is_on_floor():
		velocity.x = _empuje * velocidad_empuje
	else:
		# En el aire no avanza: en cuanto se queda sin apoyo cae derecho.
		velocity.x = 0.0
		velocity.y += gravedad * delta
	_empuje = 0.0
	move_and_slide()


func _draw() -> void:
	var dibujo := Rect2(-LADO / 2.0, -LADO, LADO, LADO)
	draw_texture_rect_region(TEXTURA, dibujo, REGION)
	draw_rect(dibujo.grow(-0.5), COLOR_BORDE, false, 1.0)


## La llama el jugador en cada fotograma que camina contra el bloque. direccion es -1 o 1.
func empujar(direccion: float) -> void:
	_empuje = signf(direccion)
