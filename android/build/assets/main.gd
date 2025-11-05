extends Node2D

# Pré-carrega a cena do pipe
var pipe_scene = preload("res://pipe.tscn")

# Referências aos nodes
@onready var player = $Player
@onready var score_label = $UI/ScoreLabel

# Variáveis do jogo
var score = 0
var game_started = false
var spawn_interval = 1.8  # Intervalo inicial REDUZIDO (era 2.0)

func _ready():
	print("========================================")
	print("MAIN SCENE INICIADA!")
	print("========================================")
	
	# Cria timer para spawnar pipes
	var spawn_timer = Timer.new()
	spawn_timer.name = "SpawnTimer"
	spawn_timer.wait_time = spawn_interval  # Usa a variável
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)
	spawn_timer.start()
	
	print("Timer criado e iniciado!")
	print("⚡ Intervalo de spawn: ", spawn_interval, "s | Gap: 110px | Velocidade: 180px/s")
	
	# Atualiza UI
	update_score(0)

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
