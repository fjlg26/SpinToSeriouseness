extends CharacterBody2D
var direcction : Vector2 = Vector2.ZERO
# --- Speeds ---
const MAX_SPEED_WALK  : float = 150.0
const MAX_SPEED_RUN   : float = 300.0
const MAX_SPEED_BOOST : float = 550.0   # Third speed: faster than running
const ACCELERATION    : float = 800.0
# --- Boost ---
var is_boosting    : bool  = false
var boost_timer    : float = 0.0
const BOOST_DURATION : float = 0.75    # Duration in seconds
# --- Drift ---
const FRICTION_MOVING : float = 500.0
const FRICTION_STOP   : float = 400.0
const CONTROL_MIN : float = 0.25
const CONTROL_MAX : float = 1.0

func _physics_process(delta: float) -> void:
	direcction = Input.get_vector("Left", "Right", "Up", "Down")
	var is_running := Input.is_action_pressed("Space")

	# --- Boost timer countdown ---
	if is_boosting:
		boost_timer -= delta
		if boost_timer <= 0.0:
			is_boosting = false
			boost_timer = 0.0

	# --- Choose max speed ---
	var max_speed : float
	if is_boosting:
		max_speed = MAX_SPEED_BOOST
		$AnimatedSprite2D.speed_scale = 1.75
	elif is_running:
		max_speed = MAX_SPEED_RUN
		$AnimatedSprite2D.speed_scale = 1.25
	else:
		max_speed = MAX_SPEED_WALK
		$AnimatedSprite2D.speed_scale = 1.0

	var speed_ratio : float = clamp(velocity.length() / max_speed, 0.0, 1.0)

	if direcction != Vector2.ZERO:
		var control : float = lerp(CONTROL_MAX, CONTROL_MIN, speed_ratio)
		velocity += direcction * ACCELERATION * control * delta
		var forward := velocity.normalized()
		var lateral := velocity - forward * forward.dot(velocity)
		velocity -= lateral * (1.0 - CONTROL_MIN) * delta * 10.0
	else:
		var friction_force := FRICTION_STOP * delta
		if velocity.length() <= friction_force:
			velocity = Vector2.ZERO
		else:
			velocity -= velocity.normalized() * friction_force

	if velocity.length() > max_speed:
		velocity = velocity.normalized() * max_speed

	animationWalk()
	move_and_slide()

# Call this function from anywhere to trigger the boost
func activate_boost() -> void:
	is_boosting = true
	boost_timer = BOOST_DURATION

func animationWalk():
	if direcction:
		if abs(direcction.y) >= abs(direcction.x):
			if direcction.y < 0:
				$AnimatedSprite2D.play("walkUp")
			else:
				$AnimatedSprite2D.play("walkDown")
		else:
			$AnimatedSprite2D.play("walkRight")
			$AnimatedSprite2D.flip_h = direcction.x < 0
	else:
		$AnimatedSprite2D.frame = 4



func _on_area_2d_area_entered(area: Area2D) -> void:
	print("FIred")
	activate_boost()
