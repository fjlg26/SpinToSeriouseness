extends Node2D
var employeesCollected: int = 0
func _ready():
	# Contar enemigos del nivel al cargar
	
	# Conectar cada enemigo
	for enemy in $Employees.get_children():
		enemy.exploded.connect(_on_enemy_exploded.bind())
	


func _on_enemy_exploded():
	employeesCollected += 1




func _on_goal_zone_body_entered(_body: Node2D) -> void:
	print("Great, you finished\nYou collected: ",employeesCollected)
