import 'package:flutter/material.dart';
import 'package:pilot/core/motion/prila_motion.dart';
import 'package:pilot/core/theme/prila_theme.dart';

/// Breathing dot for live things (Online). One solid dot plus one thin ring that grows and fades:
/// no glow, no gradient. Static under reduce-motion. Same widget as the Customer app.
class PrilaPulseDot extends StatefulWidget {
  const PrilaPulseDot({super.key, this.color, this.size = 8});
  final Color? color;
  final double size;

  @override
  State<PrilaPulseDot> createState() => _PrilaPulseDotState();
}

class _PrilaPulseDotState extends State<PrilaPulseDot>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (PrilaMotion.reduced(context)) {
      _c?.dispose();
      _c = null;
    } else {
      _c ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1400),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.prilaColors.pickup;
    final s = widget.size;
    final dot = Container(
      width: s,
      height: s,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
    final c = _c;
    return ExcludeSemantics(
      child: SizedBox(
        width: s * 2.4,
        height: s * 2.4,
        child: c == null
            ? Center(child: dot)
            : RepaintBoundary(
                child: AnimatedBuilder(
                  animation: c,
                  builder: (context, _) {
                    final t = Curves.easeOut.transform(c.value);
                    final ring = s * (1 + 1.4 * t);
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: ring,
                          height: ring,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: color.withValues(alpha: 0.55 * (1 - t)),
                              width: 1.5,
                            ),
                          ),
                        ),
                        dot,
                      ],
                    );
                  },
                ),
              ),
      ),
    );
  }
}
