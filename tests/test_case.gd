class_name TestCase
extends RefCounted
## Base class for test suites. Each method named test_* is one test; the runner
## calls it and then reads `failures`.

var failures: PackedStringArray = []


func expect_true(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func expect_equal(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [message, expected, actual])


func expect_near(actual: float, expected: float, tolerance: float, message: String) -> void:
	if absf(actual - expected) > tolerance:
		failures.append("%s: expected %.4f +/- %.4f, got %.4f" % [message, expected, tolerance, actual])
