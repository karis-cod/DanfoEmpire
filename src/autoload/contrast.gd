# High-contrast mode (Settings): one full-screen filter on top of every scene that pushes
# light colours lighter and dark ones darker, so every screen gets it with no layout change.
# Saved setting "high_contrast"; strength in data/game.json "high_contrast".
extends CanvasLayer

const SHADER: String = """
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float strength = 1.3;
void fragment() {
	vec3 c = texture(screen_texture, SCREEN_UV).rgb;
	COLOR = vec4(clamp((c - 0.5) * strength + 0.5, 0.0, 1.0), 1.0);
}
"""


func _ready() -> void:
	layer = 128  # above every screen
	process_mode = Node.PROCESS_MODE_ALWAYS
	var rect: ColorRect = ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE  # taps go through to the game
	var shader: Shader = Shader.new()
	shader.code = SHADER
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("strength", float(Data.game()["high_contrast"]))
	rect.material = mat
	add_child(rect)
	visible = bool(SaveStore.get_setting("high_contrast", false))
	EventBus.settings_changed.connect(func(key: String, value: Variant) -> void:
		if key == "high_contrast":
			visible = bool(value))
