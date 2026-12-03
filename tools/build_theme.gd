# Saves Ui.theme() to src/ui/theme.tres, the project's default theme.
# Run after changing src/ui/ui.gd:  "$GODOT" --headless --path . -s tools/build_theme.gd
extends SceneTree


func _init() -> void:
	_build()
	quit()


func _build() -> void:
	var err: Error = ResourceSaver.save(Ui.theme(), "res://src/ui/theme.tres")
	print("theme saved" if err == OK else "theme NOT saved: %d" % err)
