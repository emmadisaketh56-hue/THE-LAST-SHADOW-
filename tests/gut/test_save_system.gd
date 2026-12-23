extends GutTest

func before_each() -> void:
	SaveSystem.delete_save("gut_test_slot")

func after_each() -> void:
	SaveSystem.delete_save("gut_test_slot")

func test_save_round_trip() -> void:
	var expected := {"level": 3, "coins": 125, "inventory": ["medkit", "key"]}
	assert_eq(SaveSystem.write_save("gut_test_slot", expected), OK)
	assert_eq(SaveSystem.read_save("gut_test_slot"), expected)

func test_invalid_slot_rejected() -> void:
	assert_eq(SaveSystem.write_save("../escape", {"x": 1}), ERR_INVALID_PARAMETER)

func test_missing_slot_returns_empty_dictionary() -> void:
	assert_eq(SaveSystem.read_save("missing_gut_slot"), {})
