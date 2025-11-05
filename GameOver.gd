extends CanvasLayer

@onready var score_label = $Panel/VBoxContainer/ScoreLabel
@onready var high_score_label = $Panel/VBoxContainer/HighScoreLabel
@onready var restart_button = $Panel/VBoxContainer/RestartButton

var final_score = 0

func _ready():
	hide()

func show_game_over(score: int):
	final_score = score
	score_label.text = "Pontuação: " + str(score)
	
	# Verifica se é novo high score
	var is_new_high_score = ScoreManager.check_high_score(score)
	
	# Mostra o high score atual
	var current_high_score = ScoreManager.get_high_score()
	
	if is_new_high_score:
		high_score_label.text = "🏆 NOVO HIGH SCORE: " + str(current_high_score) + " 🏆"
		high_score_label.modulate = Color(1.0, 0.85, 0.0)  # Dourado
	else:
		high_score_label.text = "HIGH SCORE: " + str(current_high_score)
		high_score_label.modulate = Color.WHITE
	
	show()

func _on_restart_button_pressed():
	get_tree().reload_current_scene()
