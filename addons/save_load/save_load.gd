extends Node
class_name SaveLoad

const prefix = "user://"

static func save(_filename: String, _data, use_prefix = true):
	var file = File.new()
	var path = prefix + _filename if use_prefix else _filename
	if file.open(path, File.WRITE) != OK:
		print("Failed to open file for writing")
		return
		
	file.store_var(_data, true)
	file.flush()
	file.close()

static func load_save(_filename : String, use_prefix = true):
	var file = File.new()
	var path = prefix + _filename if use_prefix else _filename
	if file.file_exists(path):
		file.open(path, File.READ)
		var _data = file.get_var(true)
		file.close()
		return _data
	return null
	
static func ensure_dir(path: String) -> void:
	var dir = Directory.new()
	
	if not dir.dir_exists(path):
		var err = dir.make_dir_recursive(path)
		if err != OK:
			push_error("Failed to create directory: " + path)
		
		
static func delete_save(_filename: String, use_prefix = true) -> int:
	var path = prefix.plus_file(_filename) if use_prefix else _filename
	var dir = Directory.new()
	# Check whether target is a directory
	var err = dir.open(path)
	if err == OK:
		# Target is a directory
		dir.list_dir_begin(true, true)
		while true:
			var file_name = dir.get_next()
			if file_name == "":
				break
				
			var file_path = path.plus_file(file_name)
			var is_dir = dir.current_is_dir()
			err = delete_save(file_path, false)
			if err != OK:
				dir.list_dir_end()
				return err
				
		dir.list_dir_end()
		
		var parent = Directory.new()
		return parent.remove(path)
		
	else:
		
		var parent = Directory.new()
		return parent.remove(path)


