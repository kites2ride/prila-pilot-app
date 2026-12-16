import 'dart:async';

import 'package:flutter/material.dart';

/// Ticks four times a second toward the accept deadline and hands the time left to [builder].
/// Total = time left when the request first appeared (the REST poll has no separate timeout).
/// No deadline on the offer -> `left` and `fraction` are null and nothing counts down.
class OfferCountdownScope extends StatefulWidget {
  const OfferCountdownScope({
    super.key,
    required this.deadlineIso,
    required this.builder,
    this.onExpired,
  });
  final String? deadlineIso;

  /// Called once when the countdown reaches zero.
  final VoidCallback? onExpired;
  final Widget Function(BuildContext context, Duration? left, double? fraction)
  builder;

  @override
  State<OfferCountdownScope> createState() => OfferCountdownScopeState();
}

class OfferCountdownScopeState extends State<OfferCountdownScope> {
  Timer? _tick;
  Duration? _total;
  var _expiredFired = false;

  DateTime? get _deadline => widget.deadlineIso == null
      ? null
      : DateTime.tryParse(widget.deadlineIso!)?.toLocal();

  @override
  void initState() {
    super.initState();
    final d = _deadline;
    if (d != null) {
      final left = d.difference(DateTime.now());
      if (left > Duration.zero) _total = left;
      _tick = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        if (!_expiredFired && !d.isAfter(DateTime.now())) {
          _expiredFired = true;
          widget.onExpired?.call();
        }
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deadline = _deadline;
    final total = _total;
    if (deadline == null || total == null)
      return widget.builder(context, null, null);
    final left = deadline.difference(DateTime.now());
    final clamped = left.isNegative ? Duration.zero : left;
    final fraction = (clamped.inMilliseconds / total.inMilliseconds).clamp(
      0.0,
      1.0,
    );
    return widget.builder(context, clamped, fraction);
  }
}
