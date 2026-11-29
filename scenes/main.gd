extends Control
## Placeholder start screen: shows the test wave's numbers, live, so you can
## see the wave model working before there is any water to look at.
## Press R to switch between a right and a left.

var _model: WaveModel
var _clock := 0.0

@onready var _readout: Label = %Readout


func _ready() -> void:
	_model = WaveModel.new(WaveSpec.new())


func _process(delta: float) -> void:
	_clock += delta
	if _clock > 20.0:
		_clock = 0.0
	# A make-believe surfer one pocket length ahead of the start, riding at pocket
	# speed: they should stay in the pocket the whole time.
	var down_the_line := _model.pocket_speed() * cos(deg_to_rad(_model.spec.peel_angle_deg))
	var surfer_x := _model.spec.line_sign() * (_model.pocket_length() * 0.5 + down_the_line * _clock)
	_readout.text = "\n".join([
		"Test wave: %s, %.1f m, %.0f deg peel" % [
				"right" if _model.spec.direction == WaveSpec.Direction.RIGHT else "left",
				_model.spec.height_m, _model.spec.peel_angle_deg],
		"Wave speed %.2f m/s    Peel speed %.2f m/s    Pocket speed %.2f m/s" % [
				_model.celerity(), _model.peel_speed(), _model.pocket_speed()],
		"",
		"Time %.1f s    Lip at %.1f m    Surfer at %.1f m" % [_clock, _model.peel_x(_clock), surfer_x],
		"Timing: %s (%+.2f)" % [
				TimingZone.name_of(_model.zone_at(surfer_x, _clock)), _model.timing_error(surfer_x, _clock)],
		"",
		"Press R to flip the wave between right and left.",
	])


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode == KEY_R:
		var spec := _model.spec
		spec.direction = WaveSpec.Direction.LEFT if spec.direction == WaveSpec.Direction.RIGHT else WaveSpec.Direction.RIGHT
		_clock = 0.0
