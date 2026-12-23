extends Node
## Platform-aware rendering quality presets. Values are conservative defaults.
enum Profile { LOW, MEDIUM, HIGH }
var current_profile: Profile = Profile.MEDIUM

const PROFILES := {
	Profile.LOW: {"msaa": 0, "shadow_size": 1024, "foliage_density": 0.35, "vfx_budget": 0.35, "scale": 0.75},
	Profile.MEDIUM: {"msaa": 2, "shadow_size": 2048, "foliage_density": 0.7, "vfx_budget": 0.7, "scale": 0.9},
	Profile.HIGH: {"msaa": 4, "shadow_size": 4096, "foliage_density": 1.0, "vfx_budget": 1.0, "scale": 1.0}
}

func _ready() -> void:
	var default_profile := Profile.LOW if OS.has_feature("android") else Profile.MEDIUM
	var selected := str(SettingsManager.get_value("quality_profile", "LOW" if OS.has_feature("android") else "MEDIUM"))
	apply_profile(_profile_from_name(selected, default_profile))

func apply_profile(profile: Profile) -> void:
	current_profile = profile
	var config: Dictionary = PROFILES[profile]
	# MSAA is applied to the active viewport; shadow and content budgets are
	# exposed for world systems to consume without assuming a scene exists.
	get_viewport().msaa_3d = config.msaa
	ProjectSettings.set_setting("tls/quality/shadow_atlas_size", config.shadow_size)
	ProjectSettings.set_setting("tls/quality/foliage_density", config.foliage_density)
	ProjectSettings.set_setting("tls/quality/vfx_budget", config.vfx_budget)
	ProjectSettings.set_setting("tls/quality/render_scale", config.scale)

func get_profile_name() -> String:
	return Profile.keys()[current_profile]

func _profile_from_name(value: String, fallback: Profile) -> Profile:
	match value:
		"LOW": return Profile.LOW
		"MEDIUM": return Profile.MEDIUM
		"HIGH": return Profile.HIGH
	return fallback
