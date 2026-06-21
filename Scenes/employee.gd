extends Area2D

signal exploded

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		explode()

func explode():
	emit_signal("exploded")
	print("Exploded")
	# Aquí metes tu efecto: partículas, animación, sonido...
	# $AnimationPlayer.play("explode")
	# await $AnimationPlayer.animation_finished
	queue_free()
