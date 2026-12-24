class_name TestCase
extends Node
## Basis für Tests. Jede Methode, die mit "test_" beginnt, wird einzeln ausgeführt.

var failures: PackedStringArray = []


## Vor jedem Test.
func before_each() -> void:
	pass


## Nach jedem Test, auch nach fehlgeschlagenen.
func after_each() -> void:
	pass


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_equal(actual: Variant, expected: Variant, message: String) -> void:
	check(actual == expected, "%s: erwartet %s, erhalten %s" % [message, expected, actual])


func check_close(actual: float, expected: float, message: String) -> void:
	check(absf(actual - expected) < 0.001,
			"%s: erwartet %f, erhalten %f" % [message, expected, actual])
