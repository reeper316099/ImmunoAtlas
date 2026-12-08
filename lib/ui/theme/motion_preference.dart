/// Passes the macOS "Reduce motion" setting to the app. Flutter's macOS engine does not report it,
/// so macos/Runner/MainFlutterWindow.swift does, and this folds it into MediaQuery.disableAnimations.
/// Elsewhere nothing answers the channel and Flutter's own value is used unchanged.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The channel shared with the macOS runner.
const MethodChannel reduceMotionChannel = MethodChannel('immunoatlas/motion');

/// Wraps the app so every `MediaQuery.disableAnimationsOf` below it honours the setting.
class MotionPreference extends StatefulWidget {
  const MotionPreference({super.key, required this.child});

  final Widget child;

  /// Creates the state.
  @override
  State<MotionPreference> createState() => _MotionPreferenceState();
}

/// Remembers the latest value from the system.
class _MotionPreferenceState extends State<MotionPreference> {
  bool _reduce = false;

  /// Listens for changes, then asks for the current value.
  @override
  void initState() {
    super.initState();
    reduceMotionChannel.setMethodCallHandler((call) async {
      if (call.method == 'changed') _set(call.arguments == true);
    });
    _ask();
  }

  /// Reads the setting once. No answer means no extra preference.
  Future<void> _ask() async {
    try {
      _set(await reduceMotionChannel.invokeMethod<bool>('get') ?? false);
    } on MissingPluginException {
      // Not macOS.
    } on PlatformException catch (e) {
      debugPrint('could not read the motion setting: $e');
    }
  }

  /// Stores a new value.
  void _set(bool value) {
    if (mounted && value != _reduce) setState(() => _reduce = value);
  }

  /// Stops listening.
  @override
  void dispose() {
    reduceMotionChannel.setMethodCallHandler(null);
    super.dispose();
  }

  /// Adds the preference to what Flutter already knows; it never turns animations back on.
  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.maybeOf(context) ?? MediaQueryData.fromView(View.of(context));
    return MediaQuery(
      data: data.copyWith(disableAnimations: data.disableAnimations || _reduce),
      child: widget.child,
    );
  }
}
