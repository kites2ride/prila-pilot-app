import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/storage/secure_store.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/otp_code_field.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/auth/data/auth_repository.dart';
import 'package:pilot/l10n/app_localizations.dart';

class OtpPage extends ConsumerStatefulWidget {
  const OtpPage({super.key, required this.phone, this.debugCode});

  final String phone;
  final String? debugCode;

  @override
  ConsumerState<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends ConsumerState<OtpPage> {
  /// The server issues 4-digit codes (see prila-backend auth service), so the 4th digit auto-verifies.
  static const _otpLength = 4;
  static const resendCooldownSeconds = 30;

  final _controller = TextEditingController();
  Timer? _timer;
  var _secondsRemaining = resendCooldownSeconds;
  var _loading = false;
  var _resending = false;
  String? _error;
  var _tooManyAttempts = false;

  @override
  void initState() {
    super.initState();
    if (widget.debugCode != null) _controller.text = widget.debugCode!;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startTimer([int seconds = resendCooldownSeconds]) {
    _timer?.cancel();
    _secondsRemaining = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _secondsRemaining--);
      if (_secondsRemaining <= 0) t.cancel();
    });
  }

  String get _countdownLabel {
    final m = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _resend() async {
    if (_resending || _secondsRemaining > 0 || !mounted) return;
    setState(() {
      _resending = true;
      _error = null;
      _tooManyAttempts = false;
      _controller.clear();
    });
    try {
      final debug = await ref
          .read(authRepositoryProvider)
          .requestOtp(widget.phone);
      if (!mounted) return;
      // Demo / debug servers return the code; real SMS leaves the field empty for the pilot (or autofill).
      if (debug != null) _controller.text = debug;
      _startTimer();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).otpResent)),
      );
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      if (e is ServerFailure && e.statusCode == 429) {
        // Backend cooldown: show the localized message and wait as long as the server asked (Retry-After),
        // else the usual 30 s.
        setState(() => _tooManyAttempts = true);
        _startTimer(
          (e.retryAfter?.inSeconds ?? resendCooldownSeconds).clamp(1, 3600),
        );
      } else {
        setState(
          () => _error = e is NetworkFailure
              ? l10n.errorOffline
              : l10n.otpSendFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  /// Also used by the app-bar arrow and the system back gesture: the keyboard is dismissed first so it
  /// doesn't hang over the previous screen during the transition.
  Future<void> _changeNumber() async {
    final hadFocus = FocusManager.instance.primaryFocus != null;
    FocusManager.instance.primaryFocus?.unfocus();
    if (hadFocus) await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    if (context.canPop()) {
      // The phone login page is still underneath, so its text field keeps the entered number.
      context.pop();
    } else {
      // No back stack (deep link / restored state): hand the number back so it is not lost.
      context.go('/login', extra: {'phone': widget.phone});
    }
  }

  Future<void> _verify() async {
    // Double taps (button + keyboard "done" / auto-submit) must never start two verifications.
    if (_loading || !mounted) return;
    // Incomplete code: the Verify button is disabled for this too.
    if (_controller.text.trim().length != _otpLength) return;
    setState(() {
      _loading = true;
      _error = null;
      _tooManyAttempts = false;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyOtp(widget.phone, _controller.text.trim());
      ref.invalidate(authSessionProvider);
      final kyc = await ref.read(secureStoreProvider).read('kyc_status');
      if (!mounted) return;
      if (kyc == 'approved') {
        context.go('/home');
      } else if (kyc == 'pending') {
        context.go('/kyc-review');
      } else {
        context.go('/kyc');
      }
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        if (e is ServerFailure && e.statusCode == 429) {
          _tooManyAttempts = true;
        } else {
          _error = switch (e) {
            NetworkFailure() => l10n.errorOffline,
            ServerFailure(:final message) when message.trim().isNotEmpty =>
              message,
            _ => l10n.otpInvalid,
          };
        }
        // Wrong code: start over so the next full code auto-verifies again.
        _controller.clear();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.prilaColors;
    final hasError = _error != null || _tooManyAttempts;
    return PopScope(
      canPop: false, // intercept so the keyboard is dismissed before the pop
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_loading) _changeNumber();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _loading ? null : _changeNumber),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.otpTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.secondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              _formattedPhone,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          TextButton(
                            onPressed: _changeNumber,
                            style: TextButton.styleFrom(
                              foregroundColor: colors.primary,
                              minimumSize: const Size(48, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            child: Text(
                              l10n.changePhoneNumber,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: SizedBox(
                          height: 60,
                          width: _otpLength * 56.0 + (_otpLength - 1) * 12,
                          child: OtpCodeField(
                            controller: _controller,
                            length: _otpLength,
                            hasError: hasError,
                            onChanged: (v) {
                              setState(() {
                                // Editing clears the error state.
                                _error = null;
                                _tooManyAttempts = false;
                              });
                              if (v.length == _otpLength) _verify();
                            },
                          ),
                        ),
                      ),
                      if (hasError) ...[
                        const SizedBox(height: 12),
                        Text(
                          _tooManyAttempts ? l10n.otpTooManyAttempts : _error!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Center(child: _buildResend(l10n)),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: PrilaPrimaryButton(
                  label: l10n.verifyOtp,
                  height: 52,
                  onPressed: _controller.text.trim().length == _otpLength
                      ? _verify
                      : null,
                  loading: _loading,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "9876543210" -> "+91 98765 43210" (already-prefixed numbers are normalised the same way).
  String get _formattedPhone {
    var d = widget.phone.replaceAll(RegExp(r'\D'), '');
    if (d.length == 12 && d.startsWith('91')) d = d.substring(2);
    if (d.length != 10) return widget.phone;
    return '+91 ${d.substring(0, 5)} ${d.substring(5)}';
  }

  Widget _buildResend(AppLocalizations l10n) {
    final colors = context.prilaColors;
    if (_secondsRemaining > 0) {
      return SizedBox(
        height: 48,
        child: Center(
          child: Text(
            l10n.resendOtpInSeconds(_countdownLabel),
            style: TextStyle(
              color: colors.muted,
              fontFeatures: PrilaTheme.tabular,
            ),
          ),
        ),
      );
    }
    return TextButton(
      onPressed: _resending ? null : _resend,
      style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
      child: _resending
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              l10n.resendOtp,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
    );
  }
}
