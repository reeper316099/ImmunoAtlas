/// Playback position of a walkthrough. It has no clock of its own: the UI feeds it elapsed time.
library;

/// Where playback is.
class TimelineState {
  const TimelineState({this.step = 0, this.elapsed = Duration.zero, this.playing = false});

  final int step;
  final Duration elapsed;
  final bool playing;
}

/// Pure transitions between states.
class Timeline {
  Timeline(this.durations, {this.reducedMotion = false}) {
    if (durations.isEmpty || durations.any((d) => d <= Duration.zero)) {
      throw ArgumentError('a timeline needs steps with positive durations');
    }
  }

  final List<Duration> durations;

  /// With reduced motion there is no automatic playback: the learner steps by hand.
  final bool reducedMotion;

  int get _last => durations.length - 1;

  /// Starts playing; replays from the beginning if already finished.
  TimelineState play(TimelineState s) {
    if (reducedMotion) return s;
    final finished = s.step == _last && s.elapsed >= durations[_last];
    return finished
        ? const TimelineState(playing: true)
        : TimelineState(step: s.step, elapsed: s.elapsed, playing: true);
  }

  /// Stops where it is.
  TimelineState pause(TimelineState s) => TimelineState(step: s.step, elapsed: s.elapsed);

  /// Jumps to a step, clamped to the valid range, from its start. Keeps playing or paused.
  TimelineState jump(TimelineState s, int step) => TimelineState(step: step.clamp(0, _last), playing: s.playing);

  /// Next step.
  TimelineState next(TimelineState s) => jump(s, s.step + 1);

  /// Previous step.
  TimelineState previous(TimelineState s) => jump(s, s.step - 1);

  /// Moves time forward, crossing as many steps as it covers, and stops at the end.
  TimelineState advance(TimelineState s, Duration delta) {
    if (!s.playing || delta <= Duration.zero) return s;
    var step = s.step;
    var elapsed = s.elapsed + delta;
    while (elapsed >= durations[step]) {
      if (step == _last) return TimelineState(step: step, elapsed: durations[step]);
      elapsed -= durations[step];
      step++;
    }
    return TimelineState(step: step, elapsed: elapsed, playing: true);
  }

  /// Fraction complete, 0 to 1, for the progress bar. With reduced motion it counts whole steps.
  double progress(TimelineState s) {
    if (reducedMotion) return (s.step + 1) / durations.length;
    final total = durations.fold(Duration.zero, (a, b) => a + b);
    final done = durations.take(s.step).fold(s.elapsed, (a, b) => a + b);
    return done.inMicroseconds / total.inMicroseconds;
  }
}
