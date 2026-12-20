extends SceneTree

func _process(_delta: float) -> bool:
	var failed := 0
	for file in DirAccess.get_files_at("res://tests"):
		if not (file.begins_with("test_") and file.ends_with(".gd")):
			continue
		var suite = load("res://tests/" + file).new()
		for method in suite.get_method_list():
			if method.name.begins_with("test_") and not suite.call(method.name):
				failed += 1
				print("FAIL ", file, " ", method.name)
	quit(1 if failed else 0)
	return true
