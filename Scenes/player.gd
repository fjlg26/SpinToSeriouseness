extends CharacterBody2D

var direcction : Vector2 = Vector2.ZERO

# --- Speeds ---
const MAX_SPEED_WALK : float = 150.0
const MAX_SPEED_RUN  : float = 300.0
const ACCELERATION   : float = 800.0   # How quickly the character reaches max speed

# --- Drift ---
# Friction applied while the player is actively moving
const FRICTION_MOVING : float = 500.0  # High = precise control, Low = more inertia
# Friction applied when no input is pressed (braking)
const FRICTION_STOP   : float = 400.0  # High = stops quickly, Low = slides more

# Directional control based on current speed (the actual drift effect)
const CONTROL_MIN : float = 0.25  # Control at maximum speed (0.0 = no control)
const CONTROL_MAX : float = 1.0   # Control at zero speed

func _physics_process(delta: float) -> void:
	direcction = Input.get_vector("Left", "Right", "Up", "Down")

	var is_running := Input.is_action_pressed("Space")
	$AnimatedSprite2D.speed_scale = 1.25 if is_running else 1.0
	var max_speed : float = MAX_SPEED_RUN if is_running else MAX_SPEED_WALK

	# Current speed ratio relative to the speed limit
	# (0 = stopped, 1 = at max speed)
	var speed_ratio : float = clamp(velocity.length() / max_speed, 0.0, 1.0)

	if direcction != Vector2.ZERO:
		# Higher speed = less directional control -> drift effect
		var control : float = lerp(CONTROL_MAX, CONTROL_MIN, speed_ratio)
		velocity += direcction * ACCELERATION * control * delta

		# Lateral friction: slows down the velocity component
		# perpendicular to the current movement direction
		# This makes drifting feel smooth instead of abrupt
		var forward := velocity.normalized()
		var lateral := velocity - forward * forward.dot(velocity)
		velocity -= lateral * (1.0 - CONTROL_MIN) * delta * 10.0
	else:
		# No input: apply braking friction
		var friction_force := FRICTION_STOP * delta
		if velocity.length() <= friction_force:
			velocity = Vector2.ZERO
		else:
			velocity -= velocity.normalized() * friction_force

	# Smooth speed cap (no abrupt clamping)
	if velocity.length() > max_speed:
		velocity = velocity.normalized() * max_speed
	print(velocity)
	animationWalk()
	move_and_slide()

func animationWalk():
	if direcction:
		if abs(direcction.y) >= abs(direcction.x):
			if direcction.y <0:
				$AnimatedSprite2D.play("walkUp")
			else:
				$AnimatedSprite2D.play("walkDown")
		else:
			$AnimatedSprite2D.play("walkRight")
			$AnimatedSprite2D.flip_h = direcction.x < 0
			
			
	else:	
		$AnimatedSprite2D.frame = 4
		pass
