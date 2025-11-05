extends Node2D

# Velocidade de movimento - AUMENTADA
const SPEED = 180.0

# Gap (espaço) entre os canos - HARDCORE! 🔥
const GAP_SIZE = 70.0  # Apenas 3px de margem de cada lado - Muito Difícil!

func _ready():
	print("Pipe criado!")
	# Randomiza a altura dos canos (mais centralizado)
	var random_y = randf_range(250, 470)
	position.y = random_y
	print("Posição Y do pipe: ", position.y)
	print("Gap entre canos: ", GAP_SIZE)
	
	# Ajusta posição dos canos baseado no gap
	$PipeTop.position.y = -GAP_SIZE / 2 - 200
	$PipeBottom.position.y = GAP_SIZE / 2 + 200
	
	# Adiciona os canos ao grupo "pipes" para detecção de colisão
	$PipeTop.add_to_group("pipes")
	$PipeBottom.add_to_group("pipes")
	print("✅ Canos adicionados ao grupo 'pipes'")
	
	# Aplica cor verde aos canos
	apply_green_color()

func _process(delta):
	# Move o cano para a esquerda
	position.x -= SPEED * delta
	
	# Remove quando sair completamente da tela
	if position.x < -100:
		queue_free()

func apply_green_color():
	# Aplica cor verde aos sprites dos canos
	var green_color = Color(0.2, 0.8, 0.2)  # Verde vibrante
	
	# Aplica ao cano superior
	if $PipeTop.has_node("Sprite2D"):
		$PipeTop/Sprite2D.modulate = green_color
	
	# Aplica ao cano inferior
	if $PipeBottom.has_node("Sprite2D"):
		$PipeBottom/Sprite2D.modulate = green_color
	
	print("✅ Cor verde aplicada aos canos!")
