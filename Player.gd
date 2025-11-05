extends CharacterBody2D

# Constantes de física
const GRAVITY = 980.0          # Força da gravidade
const JUMP_FORCE = -400.0      # Força do pulo (negativo = para cima)
const MAX_FALL_SPEED = 500.0   # Velocidade máxima de queda

# Variável para controlar se está vivo
var is_alive = true

func _ready():
	# Posiciona o pássaro no início
	position = Vector2(100, 360)
	
	# Define como PAUSABLE para respeitar a pausa do jogo
	process_mode = Node.PROCESS_MODE_PAUSABLE
	
	# Carrega e aplica a textura do pássaro
	load_bird_texture()

func load_bird_texture():
	if has_node("Sprite2D"):
		var bird_texture = load("res://bird.png")
		if bird_texture:
			$Sprite2D.texture = bird_texture
			
			# Ajusta o tamanho proporcionalmente ao hitbox
			adjust_sprite_to_hitbox()
			
			print("🐦 Textura bird.png carregada com sucesso!")
		else:
			print("⚠️ Não foi possível carregar bird.png, usando cor padrão")
			apply_bird_color()
	else:
		print("⚠️ Sprite2D não encontrado")

func adjust_sprite_to_hitbox():
	# Obtém o tamanho desejado baseado no CollisionShape2D (AUMENTADO!)
	var desired_size = 64.0  # Aumentado de 32.0 para 64.0 (2x maior)
	
	if has_node("CollisionShape2D") and has_node("Sprite2D"):
		var collision_shape = $CollisionShape2D
		
		# Ajusta o HITBOX para o novo tamanho
		if collision_shape.shape is CircleShape2D:
			# Ajusta o raio do hitbox para corresponder ao sprite
			collision_shape.shape.radius = desired_size / 2  # 64/2 = 32px de raio
			print("📏 Raio do hitbox AJUSTADO para: ", collision_shape.shape.radius)
		
		# Obtém o tamanho atual da textura
		var texture = $Sprite2D.texture
		if texture:
			var texture_size = texture.get_size()
			print("📐 Tamanho original da textura: ", texture_size)
			
			# Calcula a escala necessária para ajustar ao hitbox
			var scale_x = desired_size / texture_size.x
			var scale_y = desired_size / texture_size.y
			
			# Usa a menor escala para manter proporção
			var final_scale = min(scale_x, scale_y)
			
			$Sprite2D.scale = Vector2(final_scale, final_scale)
			print("✅ Escala ajustada para: ", final_scale)
			print("📏 Tamanho final do sprite: ", texture_size * final_scale)
	else:
		# Fallback se não encontrar o CollisionShape
		$Sprite2D.scale = Vector2(0.1, 0.1)
		print("⚠️ CollisionShape não encontrado, usando escala padrão 0.1")

func apply_bird_color():
	# Aplica cor amarela vibrante ao pássaro (fallback)
	if has_node("Sprite2D"):
		var yellow_color = Color(1.0, 0.85, 0.0)  # Amarelo vibrante
		$Sprite2D.modulate = yellow_color
		print("🐦 Cor amarela aplicada ao pássaro!")

func _physics_process(delta):
	if not is_alive:
		return
	
	# Aplica gravidade constante
	velocity.y += GRAVITY * delta
	
	# Limita a velocidade de queda
	if velocity.y > MAX_FALL_SPEED:
		velocity.y = MAX_FALL_SPEED
	
	# Detecta input de pulo (Espaço, clique do mouse ou toque na tela)
	if Input.is_action_just_pressed("ui_accept") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		jump()
	
	# Rotaciona o pássaro baseado na velocidade vertical
	rotation = clamp(velocity.y / 500.0, -0.5, 0.5)
	
	# Move o personagem
	move_and_slide()
	
	# VERIFICA COLISÃO COM CANOS
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision:
			var collider = collision.get_collider()
			if collider:
				print("💥 Colidiu com: ", collider.name)
				# Morre ao colidir com qualquer coisa
				die()
				return  # Sai da função para evitar múltiplas chamadas
	
	# Verifica se saiu da tela (game over)
	if position.y > 720 or position.y < 0:
		die()

func jump():
	# Aplica força de pulo
	velocity.y = JUMP_FORCE

func die():
	if not is_alive:
		return  # Evita chamar die() múltiplas vezes
	
	is_alive = false
	print("💀 GAME OVER!")
	
	# Para o movimento completamente
	velocity = Vector2.ZERO
	set_physics_process(false)  # Desliga o _physics_process
	
	# Efeito visual (opcional)
	modulate = Color(1.0, 0.5, 0.5)  # Tom avermelhado
	
	# Notifica a cena principal
	var main = get_tree().root.get_node("Main")
	if main and main.has_method("on_player_death"):
		main.on_player_death()
	else:
		# Fallback: aguarda e reinicia
		await get_tree().create_timer(1.0).timeout
		if is_inside_tree():
			get_tree().reload_current_scene()

# Função para desenho customizado (se quiser adicionar um Node2D com _draw)
func draw_bird(canvas: CanvasItem):
	# Corpo (círculo amarelo)
	canvas.draw_circle(Vector2.ZERO, 16, Color(1.0, 0.85, 0.0))
	
	# Asa (elipse cinza escuro)
	canvas.draw_circle(Vector2(-8, 0), 8, Color(0.3, 0.3, 0.3))
	
	# Olho (círculo branco)
	canvas.draw_circle(Vector2(6, -4), 4, Color.WHITE)
	
	# Pupila (círculo preto)
	canvas.draw_circle(Vector2(6, -4), 2, Color.BLACK)
	
	# Bico (triângulo laranja)
	var beak = PackedVector2Array([
		Vector2(12, -2),
		Vector2(20, 0),
		Vector2(12, 2)
	])
	canvas.draw_colored_polygon(beak, Color(1.0, 0.5, 0.0))
