extends Node

# Caminho do arquivo de save
const SAVE_PATH = "user://highscore.save"

# Apenas uma variável para a maior pontuação
var high_score = 0

func _ready():
	load_high_score()

# Carrega a maior pontuação salva
func load_high_score():
	if not FileAccess.file_exists(SAVE_PATH):
		print("📝 Nenhum save encontrado, high score = 0")
		high_score = 0
		return
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			high_score = json.data.get("high_score", 0)
			print("✅ High Score carregado: ", high_score)
		else:
			print("⚠️ Erro ao parsear JSON")
			high_score = 0

# Salva a maior pontuação
func save_high_score():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		var save_data = {"high_score": high_score}
		var json_string = JSON.stringify(save_data)
		file.store_string(json_string)
		file.close()
		print("💾 High Score salvo: ", high_score)

# Verifica e atualiza o high score se necessário
func check_high_score(score: int) -> bool:
	if score > high_score:
		high_score = score
		save_high_score()
		print("🏆 NOVO HIGH SCORE: ", high_score)
		return true
	return false

# Retorna o high score atual
func get_high_score() -> int:
	return high_score

# Limpa o high score (para debug)
func clear_high_score():
	high_score = 0
	save_high_score()
	print("🗑️ High Score zerado!")
