/// Walkthrough playback ordering and boundaries.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:immunoatlas/domain/walkthrough/timeline.dart';

/// Shorthand for seconds.
Duration s(int n) => Duration(seconds: n);

/// Runs timeline tests.
void main() {
  final t = Timeline([s(2), s(3), s(5)]);
  (int, Duration, bool) view(TimelineState x) => (x.step, x.elapsed, x.playing);

  test('paused time does not move', () => expect(view(t.advance(const TimelineState(), s(9))), (0, s(0), false)));

  test('advance crosses steps and stops at the end', () {
    final playing = t.play(const TimelineState());
    expect(view(t.advance(playing, s(1))), (0, s(1), true));
    expect(view(t.advance(playing, s(2))), (1, s(0), true));
    expect(view(t.advance(playing, s(6))), (2, s(1), true));
    expect(view(t.advance(playing, s(99))), (2, s(5), false));
    expect(view(t.play(t.advance(playing, s(99)))), (0, s(0), true));
  });

  test('pause keeps position; stepping clamps at both ends', () {
    final mid = t.pause(t.advance(t.play(const TimelineState()), s(3)));
    expect(view(mid), (1, s(1), false));
    expect(view(t.previous(t.previous(mid))), (0, s(0), false));
    expect(view(t.next(t.next(t.next(mid)))), (2, s(0), false));
  });

  test('progress', () {
    expect(t.progress(const TimelineState()), 0);
    expect(t.progress(TimelineState(step: 1, elapsed: s(3))), 0.5);
  });

  test('reduced motion never plays and counts whole steps', () {
    final r = Timeline([s(2), s(3)], reducedMotion: true);
    expect(r.play(const TimelineState()).playing, isFalse);
    expect(r.next(const TimelineState()).step, 1);
    expect(r.progress(const TimelineState()), 0.5);
  });

  test('rejects empty or zero-length steps', () {
    expect(() => Timeline([]), throwsArgumentError);
    expect(() => Timeline([Duration.zero]), throwsArgumentError);
  });
}
