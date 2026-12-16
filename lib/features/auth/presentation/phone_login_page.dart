import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/support/support_config.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_brand.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/auth/data/auth_repository.dart';
import 'package:pilot/features/support/application/help_router.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/l10n/app_localizations.dart';

class PhoneLoginPage extends ConsumerStatefulWidget {
  const PhoneLoginPage({super.key, this.initialPhone});

  /// Pre-fills the number (returning from the OTP screen's "Change number").
  final String? initialPhone;

  @override
  ConsumerState<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends ConsumerState<PhoneLoginPage> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  var _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialPhone ?? '';
    _controller.addListener(() => setState(() {}));
    _focus.addListener(() => setState(() {}));
    // Background refresh of the helpline so Help is current (cache/fallback keeps working offline).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(supportConfigProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _ready => _controller.text.trim().length >= 10;

  Future<void> _submit() async {
    final phone = _controller.text.trim();
    if (phone.length < 10) {
      setState(() => _error = 'Enter a valid phone number');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final debug = await ref.read(authRepositoryProvider).requestOtp(phone);
      if (!mounted) return;
      context.push('/otp', extra: {'phone': phone, 'debugCode': debug});
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(
        () => _error = e is ServerFailure && e.statusCode == 429
            ? l10n.otpTooManyAttempts
            : e is NetworkFailure
            ? l10n.errorOffline
            : l10n.otpSendFailed,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final banner = dark ? const Color(0xFF0B1120) : const Color(0xFFEEF2FF);
    final sheet = dark ? const Color(0xFF121212) : Colors.white;
    final divider = dark ? const Color(0xFF3A3A3C) : const Color(0xFFE2E8F0);
    final idleBorder = dark ? const Color(0xFF3A3A3C) : const Color(0xFFE2E8F0);
    final topInset = MediaQuery.paddingOf(context).top;
    final linkStyle = TextStyle(
      fontWeight: FontWeight.w700,
      color: colors.primary,
    );

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: banner,
      body: LayoutBuilder(
        builder: (context, box) {
          // Short screens (small phone + keyboard): shrink the banner so the pinned footer always fits.
          final bannerHeight = topInset + (box.maxHeight < 560 ? 84 : 168);
          return Stack(
            children: [
              // Compact brand banner
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: bannerHeight,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, topInset + 16, 20, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PrilaWordmark(height: 30),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'PILOT',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Material(
                        color: dark ? const Color(0xFF1C1C1E) : Colors.white,
                        shape: const StadiumBorder(),
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: () => HelpRouter.open(context, const HelpContext.preLogin()),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.circleHelp,
                                  size: 17,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.helpLabel,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: colors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Sheet overlapping the banner by 24px; the footer stays pinned above the keyboard.
              Positioned.fill(
                top: bannerHeight - 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: sheet,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.phoneLoginTitle,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.4,
                                  color: colors.primary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.phoneLoginSubtitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: colors.muted,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                height: 56,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: _focus.hasFocus
                                        ? colors.primary
                                        : idleBorder,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      '+91',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: colors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Container(
                                      width: 1,
                                      height: 22,
                                      color: divider,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: _controller,
                                        focusNode: _focus,
                                        keyboardType: TextInputType.phone,
                                        maxLength: 10,
                                        cursorColor: colors.primary,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: colors.primary,
                                          fontFeatures: PrilaTheme.tabular,
                                        ),
                                        decoration: InputDecoration(
                                          counterText: '',
                                          hintText: l10n.phoneHint,
                                          hintStyle: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w400,
                                            color: colors.muted.withValues(
                                              alpha: 0.8,
                                            ),
                                          ),
                                          filled: false,
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  _error!,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: colors.danger,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      // Sticky footer
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text.rich(
                                TextSpan(
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.45,
                                    color: colors.muted,
                                  ),
                                  children: [
                                    TextSpan(text: l10n.consentPrefix),
                                    TextSpan(
                                      text: l10n.termsLink,
                                      style: linkStyle,
                                    ),
                                    TextSpan(text: l10n.consentAnd),
                                    TextSpan(
                                      text: l10n.privacyLink,
                                      style: linkStyle,
                                    ),
                                    TextSpan(text: l10n.consentSuffix),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              PrilaPrimaryButton(
                                label: l10n.sendOtp,
                                loading: _loading,
                                onPressed: _ready ? _submit : null,
                                disabledFill: dark
                                    ? const Color(0xFF2C2C2E)
                                    : const Color(0xFFF1F5F9),
                                disabledInk: const Color(0xFF94A3B8),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
