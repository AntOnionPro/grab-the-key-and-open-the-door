extends Control
## Pantalla de Game Over. La muestra el gestor de niveles cuando el jugador pierde los
## 3 corazones (#3); se puede reintentar el nivel o regresar al menú principal.

@onready var _boton_reintentar: Button = $Botones/BotonReintentar
@onready var _boton_volver: Button = $Botones/BotonVolver


func _ready() -> void:
	_boton_reintentar.pressed.connect(GestorNiveles.reintentar_nivel)
	_boton_volver.pressed.connect(GestorNiveles.ir_al_menu)
