import 'dart:async';

import 'package:pilot/core/motion/prila_motion.dart';

/// Entrance animations are off in widget tests unless a test opts in (flutter_animate always starts a timer).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  PrilaMotion.enabled = false;
  await testMain();
}
