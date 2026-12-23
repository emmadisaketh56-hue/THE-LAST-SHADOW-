extends GutTest

func before_each() -> void:
	SettingsManager.reset()

func test_settings_clamp_volume() -> void:
	assert_eq(SettingsManager.set_value("master_volume", 4.0), OK)
	assert_eq(SettingsManager.get_value("master_volume"), 1.0)

func test_settings_reject_unknown_key() -> void:
	assert_eq(SettingsManager.set_value("api_secret", "never"), ERR_INVALID_PARAMETER)

func test_game_state_transition_rules() -> void:
	assert_true(GameManager._is_transition_allowed(GameManager.GameState.BOOT, GameManager.GameState.MENU))
	assert_false(GameManager._is_transition_allowed(GameManager.GameState.BOOT, GameManager.GameState.IN_GAME))

func test_quality_profiles_exist() -> void:
	assert_eq(QualityProfileManager.PROFILES.size(), 3)
	assert_true(QualityProfileManager.PROFILES.has(QualityProfileManager.Profile.LOW))
