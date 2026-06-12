extends Node2D

func _ready():
	# Memastikan animasi intro langsung jalan saat game dibuka
	$AnimationPlayer.play("intro_jalan")

func ganti_ke_lobby():
	# Pastikan nama filenya sama persis (termasuk huruf besar/kecil)
	get_tree().change_scene_to_file("res://Lobby.tscn")
