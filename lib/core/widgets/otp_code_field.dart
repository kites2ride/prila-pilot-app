import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pilot/core/theme/prila_theme.dart';

/// Login OTP entry: ONE invisible [TextField] (so the OS keyboard, SMS autofill and paste work) plus
/// [length] display-only cells. The field has no selection, cursor or magnifier, so Android never shows
/// selection handles. Cells are 56x60, 12dp radius, 12dp apart.
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.length = 4,
    this.hasError = false,
    this.autofocus = true,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final int length;
  final bool hasError;
  final bool autofocus;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_rebuild);
    widget.controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(OtpCodeField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_rebuild);
      widget.controller.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    _focus
      ..removeListener(_rebuild)
      ..dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.prilaColors;
    final code = widget.controller.text;
    final activeIndex = _focus.hasFocus && code.length < widget.length ? code.length : -1;
    final digitStyle = theme.textTheme.titleLarge?.copyWith(
      fontFamily: PrilaTheme.fontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: colors.primary,
      fontFeatures: PrilaTheme.tabular,
    );
    final cells = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          _cell(theme, digitStyle, i < code.length ? code[i] : '', i == activeIndex),
        ],
      ],
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(child: cells),
        // The only real input: invisible, covers the cells so a tap anywhere opens the keyboard.
        Positioned.fill(
          child: TextField(
            key: const ValueKey('otp-input'),
            controller: widget.controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: widget.length,
            enableInteractiveSelection: false,
            showCursor: false,
            enableSuggestions: false,
            autocorrect: false,
            onChanged: widget.onChanged,
            style: const TextStyle(color: Colors.transparent, fontSize: 1),
            decoration: const InputDecoration(
              counterText: '',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }

  Widget _cell(ThemeData theme, TextStyle? style, String digit, bool active) {
    final Color border;
    final double width;
    if (widget.hasError) {
      border = theme.colorScheme.error;
      width = 1.5;
    } else if (active) {
      border = context.prilaColors.primary;
      width = 2;
    } else {
      border = theme.dividerColor;
      width = 1;
    }
    return Container(
      width: 56,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: width),
      ),
      child: Text(digit, style: style),
    );
  }
}
