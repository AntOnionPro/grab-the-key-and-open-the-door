extends Node
## Sabe qué niveles hay, en qué orden y cuál se está jugando, y hace los cambios de escena
## entre el menú, los niveles, Game Over y la pantalla de fin. También lleva los corazones que
## le quedan al jugador en el nivel actual, el tiempo y los reintentos de la partida, y las
## opciones que se eligen en el menú.
##
## Es un autoload (Proyecto → Configuración del proyecto → Globales) con el nombre
## GestorNiveles, así que existe en todas las escenas y no se reinicia al cambiar de nivel.

## Se emite cuando el jugador pierde un corazón, para que el HUD lo muestre en ese momento.
signal corazones_cambiaron(cantidad: int)

## Total de niveles del juego; es el número que muestra el contador "Nivel X / 10".
const TOTAL_NIVELES := 10

## Escenas de los niveles, en orden. Cada nivel nuevo se agrega al final de la lista.
const NIVELES: Array[String] = [
	"res://niveles/nivel_1.tscn",
	"res://niveles/nivel_2.tscn",
	"res://niveles/nivel_3.tscn",
	"res://niveles/nivel_4.tscn",
	"res://niveles/nivel_5.tscn",
	"res://niveles/nivel_6.tscn",
	"res://niveles/nivel_7.tscn",
	"res://niveles/nivel_8.tscn",
	"res://niveles/nivel_9.tscn",
	"res://niveles/nivel_10.tscn",
]

const ESCENA_MENU := "res://menu/menu.tscn"
const ESCENA_GAME_OVER := "res://game_over/game_over.tscn"
const ESCENA_FIN_JUEGO := "res://fin_juego/fin_juego.tscn"

## Archivo donde se guardan las opciones, para que sigan igual al volver a abrir el juego.
const ARCHIVO_OPCIONES := "user://opciones.cfg"
const SECCION_AYUDAS := "ayudas"
const OPCION_FANTASMA := "fantasma"

## Corazones con los que el jugador empieza cada nivel.
const CORAZONES_INICIALES := 3

## Posición en NIVELES del nivel que se está jugando (0 es el nivel 1).
var indice_actual := 0
## Corazones que le quedan al jugador en el nivel actual. Vuelven a CORAZONES_INICIALES
## cada vez que se carga un nivel, pero no al reaparecer.
var corazones := CORAZONES_INICIALES
## Último intento en el nivel actual, para el fantasma; null si no hay. Vive aquí porque el nivel
## se recarga al reaparecer.
var grabacion: Grabacion = null
## true si el fantasma del intento anterior aparece en los niveles.
var fantasma_activo := true
## Veces que se eligió REINTENTAR en Game Over en la partida actual. Perder un corazón y
## reaparecer no cuenta.
var reintentos := 0

## Segundos de la partida que ya se contaron, sin el tramo que está corriendo.
var _tiempo_acumulado := 0.0
## Cuándo empezó a correr el tiempo, en microsegundos desde que se abrió el juego
## (Time.get_ticks_usec()), o -1 si está detenido. Se usa el reloj del sistema y no la suma de
## los delta, para que el tiempo no se desfase en una partida larga.
var _inicio_tramo := -1


func _ready() -> void:
	var opciones := ConfigFile.new()
	# La primera vez el archivo no existe y se quedan los valores de fábrica.
	if opciones.load(ARCHIVO_OPCIONES) == OK:
		fantasma_activo = opciones.get_value(SECCION_AYUDAS, OPCION_FANTASMA, true)


## Enciende o apaga el fantasma y lo guarda. La llama el menú.
func cambiar_fantasma(activo: bool) -> void:
	fantasma_activo = activo
	var opciones := ConfigFile.new()
	opciones.set_value(SECCION_AYUDAS, OPCION_FANTASMA, activo)
	opciones.save(ARCHIVO_OPCIONES)


## Número del nivel actual contando desde 1, para mostrarlo en pantalla.
func numero_nivel() -> int:
	return indice_actual + 1


## Segundos que lleva la partida. Solo cuenta el tiempo dentro de los niveles: no corre en
## Game Over ni en la pantalla de fin.
func tiempo_partida() -> float:
	if _inicio_tramo < 0:
		return _tiempo_acumulado
	return _tiempo_acumulado + (Time.get_ticks_usec() - _inicio_tramo) / 1000000.0


## Empieza una partida nueva desde el nivel 1, con el tiempo y los reintentos en 0.
func iniciar_partida() -> void:
	indice_actual = 0
	reintentos = 0
	_tiempo_acumulado = 0.0
	_inicio_tramo = -1
	_cargar_nivel_actual()


func siguiente_nivel() -> void:
	if indice_actual + 1 < NIVELES.size():
		indice_actual += 1
		_cargar_nivel_actual()
	else:
		# Fin del juego (GDD, Guión): se detiene el tiempo y se muestra la pantalla de fin.
		_detener_tiempo()
		get_tree().change_scene_to_file(ESCENA_FIN_JUEGO)


## Vuelve a empezar el nivel actual con todos los corazones y cuenta un reintento. La llama
## Game Over.
func reintentar_nivel() -> void:
	reintentos += 1
	_cargar_nivel_actual()


func ir_al_menu() -> void:
	_detener_tiempo()
	get_tree().change_scene_to_file(ESCENA_MENU)


## La llama reaparecer() cuando el jugador se quedó sin corazones.
func mostrar_game_over() -> void:
	_detener_tiempo()
	get_tree().change_scene_to_file(ESCENA_GAME_OVER)


## Resta un corazón. La llama el jugador en el momento del golpe, así el HUD vacía el
## corazón de inmediato (Storyboard, escena 07), antes de reaparecer.
func perder_corazon() -> void:
	corazones = maxi(corazones - 1, 0)
	corazones_cambiaron.emit(corazones)


## Después del efecto de daño: si le quedan corazones, el jugador reaparece al inicio del
## nivel actual; si no, se muestra Game Over.
func reaparecer() -> void:
	if corazones > 0:
		# Recargar la escena deja el nivel como al principio: el jugador en el punto de
		# inicio y la llave en su lugar. Los corazones no se pierden porque viven aquí.
		get_tree().reload_current_scene()
	else:
		mostrar_game_over()


func _cargar_nivel_actual() -> void:
	corazones = CORAZONES_INICIALES
	grabacion = null
	_correr_tiempo()
	get_tree().change_scene_to_file(NIVELES[indice_actual])


## Hace correr el tiempo de la partida. Si ya corría, no hace nada.
func _correr_tiempo() -> void:
	if _inicio_tramo < 0:
		_inicio_tramo = Time.get_ticks_usec()


## Detiene el tiempo de la partida y suma el tramo que estaba corriendo.
func _detener_tiempo() -> void:
	if _inicio_tramo >= 0:
		_tiempo_acumulado = tiempo_partida()
		_inicio_tramo = -1
