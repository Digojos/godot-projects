extends Node2D

# Pré-carrega a cena do pipe
var pipe_scene = preload("res://pipe.tscn")
var game_over_scene = preload("res://GameOver.tscn")

# Referências aos nodes
@onready var player = $Player
@onready var score_label = $UI/ScoreLabel

# Variáveis do jogo
var score = 0
var game_started = false
var spawn_interval = 1.8  # Intervalo inicial REDUZIDO (era 2.0)
var game_over_ui = null

# Música de fundo
var music_player: AudioStreamPlayer
var is_muted = false
var mute_button: Button
var start_button: Button

func _ready():
	print("========================================")
	print("MAIN SCENE INICIADA!")
	print("========================================")
	
	# Configura música de fundo
	setup_music()
	
	# Configura botões de UI
	setup_mute_button()
	setup_start_button()
	
	# Pausa o jogo até apertar START
	get_tree().paused = true
	
	# Cria timer para spawnar pipes (mas não inicia ainda)
	var spawn_timer = Timer.new()
	spawn_timer.name = "SpawnTimer"
	spawn_timer.wait_time = spawn_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	spawn_timer.process_mode = Node.PROCESS_MODE_PAUSABLE  # Afetado pela pausa
	add_child(spawn_timer)
	
	print("Timer criado! Aguardando START...")
	print("⚡ Intervalo de spawn: ", spawn_interval, "s | Gap: 70px | Velocidade: 180px/s")
	
	# Atualiza UI
	update_score(0)

func setup_music():
	# Cria o player de áudio
	music_player = AudioStreamPlayer.new()
	music_player.name = "BackgroundMusic"
	add_child(music_player)
	
	# Carrega a música
	var soundtrack = load("res://soundtrack.mp3")
	if soundtrack:
		music_player.stream = soundtrack
		music_player.volume_db = -8.0  # Volume ajustado (ajuste conforme necessário)
		music_player.autoplay = true
		music_player.play()
		print("🎵 Música de fundo carregada e tocando!")
	else:
		print("❌ Erro ao carregar soundtrack.mp3")

func setup_mute_button():
	# Cria o botão de mute
	mute_button = Button.new()
	mute_button.name = "MuteButton"
	mute_button.text = "🔊"
	
	# Posiciona no canto superior ESQUERDO (longe da área de jogo)
	mute_button.position = Vector2(10, 10)
	mute_button.size = Vector2(60, 60)
	
	# IMPORTANTE: Permite que o botão funcione mesmo quando o jogo está pausado
	mute_button.process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Estiliza o botão
	mute_button.theme_type_variation = "Button"
	mute_button.add_theme_font_size_override("font_size", 32)
	
	# IMPORTANTE: Faz o botão consumir o clique para não passar para o jogo
	mute_button.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# Conecta o sinal de clique
	mute_button.pressed.connect(_on_mute_button_pressed)
	
	# Adiciona ao UI
	$UI.add_child(mute_button)
	print("🔊 Botão de mute criado!")

func setup_start_button():
	# Cria o botão de START
	start_button = Button.new()
	start_button.name = "StartButton"
	start_button.text = "▶ INICIAR"
	
	# Centraliza na tela
	start_button.position = Vector2(140, 300)
	start_button.size = Vector2(200, 80)
	
	# IMPORTANTE: Permite que o botão funcione mesmo quando o jogo está pausado
	start_button.process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Estiliza o botão
	start_button.add_theme_font_size_override("font_size", 28)
	
	# Faz o botão consumir o clique
	start_button.mouse_filter = Control.MOUSE_FILTER_STOP
	
	# Conecta o sinal de clique
	start_button.pressed.connect(_on_start_button_pressed)
	
	# Adiciona ao UI
	$UI.add_child(start_button)
	print("▶ Botão START criado!")

func _on_start_button_pressed():
	print("🎮 JOGO INICIADO!")
	
	# Remove o botão START
	start_button.queue_free()
	
	# Oculta o botão de MUTE durante o jogo
	if mute_button:
		mute_button.hide()
		print("🔇 Botão de mute ocultado durante o jogo")
	
	# Inicia o jogo
	game_started = true
	get_tree().paused = false
	
	# Inicia o spawn de pipes
	if has_node("SpawnTimer"):
		$SpawnTimer.start()
	
	# Habilita o player para jogar
	if player:
		player.is_alive = true

func _on_mute_button_pressed():
	is_muted = !is_muted
	
	if is_muted:
		# Muta a música
		if music_player:
			music_player.volume_db = -80  # Volume muito baixo = mudo
		mute_button.text = "🔇"
		print("🔇 Música mutada")
	else:
		# Restaura o volume
		if music_player:
			music_player.volume_db = -8.0
		mute_button.text = "🔊"
		print("🔊 Música ativada")

func _on_spawn_timer_timeout():
	print("Tentando spawnar pipe...")
	spawn_pipe()

func spawn_pipe():
	print("Spawnando pipe!")
	# Instancia um novo pipe
	var pipe = pipe_scene.instantiate()
	
	# Posiciona fora da tela à direita
	pipe.position.x = 550
	
	# Adiciona à cena
	add_child(pipe)
	
	# Conecta o sinal de pontuação
	pipe.get_node("ScoreArea").body_entered.connect(_on_score_area_entered.bind(pipe))

func _on_score_area_entered(body, pipe):
	# Verifica se foi o player que passou
	if body.name == "Player":
		score += 1
		update_score(score)
		
		# Aumenta dificuldade a cada 3 pontos (antes era 5)
		if score % 3 == 0:
			increase_difficulty()
		
		# Desconecta para não contar múltiplas vezes
		pipe.get_node("ScoreArea").body_entered.disconnect(_on_score_area_entered)

func increase_difficulty():
	# Diminui o intervalo de spawn de forma mais agressiva
	spawn_interval = max(0.9, spawn_interval - 0.12)
	$SpawnTimer.wait_time = spawn_interval
	print("🔥🔥🔥 DIFICULDADE AUMENTADA! Intervalo: ", spawn_interval, "s")

func update_score(new_score):
	score = new_score
	score_label.text = str(score)

# Função chamada quando o jogador morre
func on_player_death():
	print("💀 Player morreu com pontuação: ", score)
	
	# Para o spawn de pipes
	if has_node("SpawnTimer"):
		$SpawnTimer.stop()
	
	# Para a música de fundo
	if music_player and music_player.playing:
		music_player.stop()
		print("🔇 Música parada ao morrer")
	
	# Mostra o botão de mute novamente na tela de Game Over
	if mute_button:
		mute_button.show()
		print("🔊 Botão de mute visível novamente")
	
	# Mostra tela de game over
	if game_over_ui == null:
		game_over_ui = game_over_scene.instantiate()
		add_child(game_over_ui)
	
	game_over_ui.show_game_over(score)
