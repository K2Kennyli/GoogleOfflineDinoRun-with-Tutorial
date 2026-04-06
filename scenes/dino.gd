extends CharacterBody2D

var GRAVITY : int = 6000
const JUMP_SPEED : int = -2200

func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	if is_on_floor():
		GRAVITY = 6000
		if not get_parent().game_running:
			$AnimatedSprite2D.play("Idle")
		else:
			$CollisionShape2D.disabled = false
			if Input.is_action_pressed("ui_accept"):
				velocity.y = JUMP_SPEED
				#$AudioStreamPlayer.play()
			elif Input.is_action_pressed("ui_down"):
				$AnimatedSprite2D.play("Duck")
				$CollisionShape2D.disabled = true
			else:
				$AnimatedSprite2D.play("Run")
	else:
		$AnimatedSprite2D.play("Jump")
		
		if Input.is_action_pressed("ui_down"):
			$AnimatedSprite2D.play("Duck")
			$CollisionShape2D.disabled = true
			GRAVITY = 12000
	move_and_slide()
		
