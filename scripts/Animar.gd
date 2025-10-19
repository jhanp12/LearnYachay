extends Node2D

@onready var chiken: AnimatedSprite2D = $chiken
@onready var chiken_2: AnimatedSprite2D = $chiken2

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	chiken.play("Chiken")
	chiken_2.play("Chiken")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
