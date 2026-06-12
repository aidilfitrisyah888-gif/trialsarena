extends StaticBody2D

func _ready():
	# Matikan semua tembok di awal (kecuali Tembok1 jika mau aktif duluan)
	$Tembok1.set_deferred("disabled", true)
	$Tembok2.set_deferred("disabled", true)
	$Tembok3.set_deferred("disabled", true)
	$Tembok4.set_deferred("disabled", true)
	$Tembok5.set_deferred("disabled", true)
	$Tembok6.set_deferred("disabled", true)
	$Tembok7.set_deferred("disabled", true)
	$Tembok8.set_deferred("disabled", true)
	$Tembok9.set_deferred("disabled", true)
	$Tembok10.set_deferred("disabled", true)
	$Tembok11.set_deferred("disabled", true)
	$Tembok12.set_deferred("disabled", true)
	$Tembok13.set_deferred("disabled", true)
	$Tembok14.set_deferred("disabled", true)
	$Tembok15.set_deferred("disabled", true)


# Fungsi tunggal untuk menerima perintah dari Area mana pun
func _on_sensor_diaktifkan(body: Node2D, nama_tembok: String) -> void:
	if body.name == "Player":
		var tembok = get_node_or_null(nama_tembok)
		
		if tembok:
			tembok.set_deferred("disabled", false)
			Global.save_data()
