extends Area2D

var speed := 250.0
var texture: Texture2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	sprite.texture = texture

	var box := RectangleShape2D.new()
	box.size = texture.get_size() * sprite.scale * Vector2(0.8, 0.96)
	shape.shape = box

	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position.x -= get_parent().speed * delta
	if position.x < -300.0:
		queue_free()

func _on_body_entered(_body: Node2D) -> void:
	get_tree().reload_current_scene.call_deferred()
