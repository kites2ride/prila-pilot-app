import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pilot/core/theme/prila_theme.dart';

/// Slide-to-confirm pill: drag the thumb past 72% to fire [onSlideComplete].
///
/// * Released early -> springs back to the start (220 ms, easeOutCubic).
/// * Past 72% -> heavy haptic, thumb locks at the right edge and shows a spinner while the
///   callback runs.
/// * The callback returns `true` when it worked (the thumb stays locked; the screen usually moves
///   on) and `false` or throws when it failed (the thumb resets so the pilot can retry).
///
/// Flat, no gradients. The track defaults to the Prila green; pass [trackColor] for others
/// (ink colour for "Complete ride"). Text and thumb colours flip automatically on light tracks.
class PrilaSlideButton extends StatefulWidget {
  const PrilaSlideButton({
    super.key,
    required this.label,
    required this.onSlideComplete,
    this.trackColor,
    this.enabled = true,
  });

  final String label;
  final Future<bool> Function() onSlideComplete;
  final Color? trackColor;
  final bool enabled;

  static const double height = 58;
  static const double thumbSize = 50;
  static const double inset = 4;

  /// Share of the track the thumb must pass before the action fires.
  static const double threshold = 0.72;

  @override
  State<PrilaSlideButton> createState() => _PrilaSlideButtonState();
}

class _PrilaSlideButtonState extends State<PrilaSlideButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, value: 0);
  var _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _springBack() => _c.animateTo(0, duration: const Duration(milliseconds: 220), curve: Curves.easeOutCubic);

  Future<void> _fire() async {
    if (_busy) return;
    setState(() => _busy = true);
    _c.animateTo(1, duration: const Duration(milliseconds: 90), curve: Curves.easeOut);
    HapticFeedback.heavyImpact();
    var ok = false;
    try {
      ok = await widget.onSlideComplete();
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (!ok) {
      setState(() => _busy = false);
      _springBack();
    }
    // On success the thumb stays locked at the end until the parent replaces this widget.
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final base = widget.trackColor ?? colors.pickup;
    final track = widget.enabled ? base : base.withValues(alpha: 0.4);
    final lightTrack = base.computeLuminance() > 0.6;
    final ink = lightTrack ? const Color(0xFF0F172A) : Colors.white;
    final thumb = lightTrack ? const Color(0xFF0F172A) : Colors.white;
    final thumbIcon = lightTrack ? Colors.white : base;
    final canDrag = widget.enabled && !_busy;

    return Semantics(
      button: true,
      enabled: canDrag,
      label: widget.label,
      // Sliding is not possible with a screen reader: a plain activate does the same thing.
      onTap: canDrag ? _fire : null,
      excludeSemantics: true,
      child: SizedBox(
        height: PrilaSlideButton.height,
        child: LayoutBuilder(
          builder: (context, box) {
            final travel = (box.maxWidth - PrilaSlideButton.thumbSize - PrilaSlideButton.inset * 2).clamp(1.0, double.infinity);
            return AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final v = _c.value;
                final thumbLeft = PrilaSlideButton.inset + travel * v;
                return Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: track, borderRadius: BorderRadius.circular(999)),
                      ),
                    ),
                    // Progress fill that trails the thumb.
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: thumbLeft + PrilaSlideButton.thumbSize + PrilaSlideButton.inset,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: ink.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    // Label fades out as the thumb crosses it.
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: PrilaSlideButton.thumbSize + PrilaSlideButton.inset * 2,
                          right: 16,
                        ),
                        child: Center(
                          child: Opacity(
                            opacity: (1 - v / 0.55).clamp(0.0, 1.0),
                            child: Text(
                              widget.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ink,
                                fontFeatures: PrilaTheme.tabular,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: thumbLeft,
                      top: PrilaSlideButton.inset,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragStart: canDrag ? (_) => _c.stop() : null,
                        onHorizontalDragUpdate: canDrag
                            ? (d) => _c.value = (_c.value + d.delta.dx / travel).clamp(0.0, 1.0)
                            : null,
                        onHorizontalDragEnd: canDrag
                            ? (_) => _c.value >= PrilaSlideButton.threshold ? _fire() : _springBack()
                            : null,
                        onHorizontalDragCancel: canDrag ? _springBack : null,
                        child: Container(
                          width: PrilaSlideButton.thumbSize,
                          height: PrilaSlideButton.thumbSize,
                          decoration: BoxDecoration(color: thumb, shape: BoxShape.circle),
                          child: Center(
                            child: _busy
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2.2, color: thumbIcon),
                                  )
                                : Icon(Icons.double_arrow_rounded, size: 26, color: thumbIcon),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
