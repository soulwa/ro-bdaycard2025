extends Node

var wish_made: bool
var wish: String

func _ready() -> void:
	# try to load save data from file
	wish_made = false
	wish = ""
	load_game()

func load_game():
	if not FileAccess.file_exists("user://wish.save"):
		return

	var save_file = FileAccess.open("user://wish.save", FileAccess.READ)
	while save_file.get_position() < save_file.get_length():
		var json_string = save_file.get_line()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if not parse_result == OK:
			print("Issue: save data could not be parsed. Bailing.")
			return
		var node_data = json.data
		
		if typeof(node_data) != TYPE_DICTIONARY:
			print("Issue: save data is not a dictionary. Bailing.")
			return
		
		if node_data.has("wish_made"):
			wish_made = node_data.get("wish_made")
		if node_data.has("wish"):
			self.wish = node_data.get("wish")


func save_game(wish: String):
	if not wish_made:
		var save_file = FileAccess.open("user://wish.save", FileAccess.WRITE)
		wish_made = true
		self.wish = wish
		
		var data = {
			"wish": self.wish,
			"wish_made": wish_made
		}
		var json_string = JSON.stringify(data)
		save_file.store_line(json_string)
		print("saved!")
