extends TestCase
## The peel model against hand-worked numbers, and rights against lefts.


func _model(direction := WaveSpec.Direction.RIGHT, height := 1.5, angle := 45.0, start := 0.0) -> WaveModel:
	return WaveModel.new(WaveSpec.new(direction, height, 12.0, angle, start))


func test_speeds_for_a_head_high_wave() -> void:
	# H = 1.5 m breaks in 1.5 / 0.78 = 1.923 m of water; c = sqrt(9.81 * 1.923).
	var model := _model()
	expect_near(model.breaking_depth_m(), 1.923, 0.001, "breaking depth")
	expect_near(model.celerity(), 4.343, 0.001, "celerity")
	expect_near(model.peel_speed(), 4.343, 0.001, "peel speed at 45 deg equals celerity")
	expect_near(model.pocket_speed(), 6.142, 0.001, "pocket speed at 45 deg is c * sqrt(2)")


func test_smaller_peel_angle_is_faster() -> void:
	expect_true(_model(WaveSpec.Direction.RIGHT, 1.5, 30.0).peel_speed()
			> _model(WaveSpec.Direction.RIGHT, 1.5, 60.0).peel_speed(),
			"a 30 deg wave peels faster than a 60 deg wave")


func test_peel_waits_at_the_peak_until_the_wave_breaks() -> void:
	var model := _model(WaveSpec.Direction.RIGHT, 1.5, 45.0, 10.0)
	expect_equal(model.peel_x(0.0), 0.0, "before breaking")
	expect_equal(model.peel_x(10.0), 0.0, "at the moment it breaks")
	expect_near(model.peel_x(12.0), 2.0 * model.peel_speed(), 0.0001, "two seconds after")


func test_lefts_peel_the_other_way() -> void:
	var right := _model(WaveSpec.Direction.RIGHT)
	var left := _model(WaveSpec.Direction.LEFT)
	expect_near(left.peel_x(3.0), -right.peel_x(3.0), 0.0001, "mirror image")


func test_timing_offset_is_the_same_for_rights_and_lefts() -> void:
	var right := _model(WaveSpec.Direction.RIGHT)
	var left := _model(WaveSpec.Direction.LEFT)
	var t := 2.0
	var ahead := 1.0
	expect_near(right.timing_offset(right.peel_x(t) + ahead, t), ahead, 0.0001, "right, ahead")
	expect_near(left.timing_offset(left.peel_x(t) - ahead, t), ahead, 0.0001, "left, ahead")


func test_zones_from_the_curl_to_the_shoulder() -> void:
	var model := _model()  # 1.5 m: pocket to 2.25 m ahead, shoulder from 7.5 m.
	var t := 4.0
	var peel := model.peel_x(t)
	expect_equal(model.zone_at(peel - 0.5, t), TimingZone.Zone.TOO_DEEP, "behind the peel")
	expect_equal(model.zone_at(peel + 1.0, t), TimingZone.Zone.POCKET, "just ahead")
	expect_equal(model.zone_at(peel + 2.25, t), TimingZone.Zone.POCKET, "edge of the pocket")
	expect_equal(model.zone_at(peel + 5.0, t), TimingZone.Zone.EARLY, "out on the face")
	expect_equal(model.zone_at(peel + 7.5, t), TimingZone.Zone.SHOULDER, "on the shoulder")


func test_timing_error_runs_from_minus_one_to_plus_one() -> void:
	var model := _model()
	var t := 4.0
	var peel := model.peel_x(t)
	var heart := model.pocket_length() * 0.5
	expect_near(model.timing_error(peel + heart, t), 0.0, 0.0001, "heart of the pocket")
	expect_near(model.timing_error(peel, t), -1.0, 0.0001, "at the curl")
	expect_near(model.timing_error(peel - 10.0, t), -1.0, 0.0001, "deep in the foam")
	expect_near(model.timing_error(peel + model.shoulder_start(), t), 1.0, 0.0001, "shoulder")
	expect_near(model.timing_error(peel + 100.0, t), 1.0, 0.0001, "far out")


func test_a_surfer_at_pocket_speed_holds_the_pocket() -> void:
	# Riding at pocket speed along the face at the peel angle keeps pace with the
	# peel down the line: the down-the-line component is v_surf * cos(alpha).
	var model := _model()
	var down_the_line := model.pocket_speed() * cos(deg_to_rad(45.0))
	var start := model.pocket_length() * 0.5
	for t in [1.0, 5.0, 20.0]:
		var surfer_x: float = start + down_the_line * t
		expect_equal(model.zone_at(surfer_x, t), TimingZone.Zone.POCKET, "still in the pocket at %ss" % t)
