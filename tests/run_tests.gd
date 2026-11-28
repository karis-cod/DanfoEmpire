# Plain test runner: extends SceneTree, no addon needed.
# Run: "$GODOT" --headless --path . -s tests/run_tests.gd
# Add one check_* function per worked example from docs/RULES.md.
# smoke.sh runs this file automatically once it exists.
extends SceneTree

var _failures: int = 0
var _checks: int = 0


func _init() -> void:
	_run()
	print("tests: ", _checks, " checks, ", _failures, " failed")
	quit(1 if _failures > 0 else 0)


func _run() -> void:
	check_harness()


func check_harness() -> void:
	expect_equal(1 + 1, 2, "harness sanity")


func expect_equal(actual: Variant, expected: Variant, label: String) -> void:
	_checks += 1
	if actual != expected:
		_failures += 1
		printerr("SCRIPT ERROR: test failed: ", label, " expected ", expected, " got ", actual)
