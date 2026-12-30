extends CharacterBody2D


@export var speed := 600.0

var wind := Vector2.ZERO

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D 


func _physics_process(_delta: float) -> void:
	
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")

	velocity = direction * speed + wind
	move_and_slide()

	position = position.clamp(Vector2.ZERO, get_viewport_rect().size)

	if direction.y < 0:
		sprite.play("up")
	elif direction.y > 0:
		sprite.play("down")
	else:
		sprite.play("idle")
