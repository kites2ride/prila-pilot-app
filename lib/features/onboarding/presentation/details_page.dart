import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/errors/error_text.dart';
import 'package:pilot/core/locale/locale_controller.dart';
import 'package:pilot/core/theme/prila_colors.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/features/support/presentation/help_button.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/features/referrals/domain/referral_view.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Short personal-details screen: city, vehicle, name, DOB (18+), gender, optional referral.
/// Saved to the server on Continue; the vehicle chosen here decides which documents the checklist asks for.
class DetailsPage extends ConsumerStatefulWidget {
  const DetailsPage({super.key});

  @override
  ConsumerState<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends ConsumerState<DetailsPage> {
  final _name = TextEditingController();
  final _referral = TextEditingController();
  String? _city;
  String? _vehicle;
  String? _gender;
  DateTime? _dob;
  var _showReferral = false;

  /// False once the server says a code is already set or documents were submitted, or after a code was
  /// just applied: the "Have a referral code?" entry is then gone completely (no link, no field).
  var _canApply = true;
  String? _referralError;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    try {
      final s = await ref.read(kycRepositoryProvider).fetchStatus();
      final p = s.profile;
      if (!mounted) return;
      setState(() {
        _name.text = p.name ?? '';
        _city = p.citySlug;
        _vehicle = p.vehicleType;
        _gender = p.gender;
        _dob = p.dob == null ? null : DateTime.tryParse(p.dob!);
        _canApply = p.referralOpen && !s.isPending && !s.isApproved;
        if (!_canApply) {
          _referral.clear();
          _showReferral = false;
        }
      });
    } catch (_) {
      // Offline or first run: start empty.
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _referral.dispose();
    super.dispose();
  }

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  bool get _ready => _city != null && _vehicle != null && _gender != null && _dob != null && _name.text.trim().length >= 2 && !_busy;

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 25, 1, 1),
      firstDate: DateTime(now.year - 90),
      lastDate: DateTime(now.year - 18, now.month, now.day),
    );
    if (d != null) setState(() => _dob = d);
  }

  void _clearReferral() => setState(() {
    _referral.clear();
    _referralError = null;
    _showReferral = false;
  });

  Future<void> _save() async {
    // Only a pilot who may still apply a code can send one.
    final code = _canApply ? normalizeReferralCode(_referral.text) : '';
    setState(() {
      _busy = true;
      _error = null;
      _referralError = null;
    });
    try {
      await ref.read(kycRepositoryProvider).saveProfile(
            language: ref.read(localeProvider)?.languageCode ?? 'en',
            citySlug: _city!,
            vehicleType: _vehicle!,
            name: _name.text.trim(),
            dob: _ymd(_dob!),
            gender: _gender!,
            referralCode: code.isEmpty ? null : code,
          );
      if (!mounted) return;
      // Saved: the entry disappears immediately, without waiting for a refetch.
      if (code.isNotEmpty) setState(() => _canApply = false);
      context.go('/kyc');
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final referral = code.isEmpty ? null : referralErrorText(l10n, e);
      final locked = e is AppFailure && (e.code == 'ALREADY_REFERRED' || e.code == 'ALREADY_ONBOARDED');
      setState(() {
        if (locked) {
          // The server will never accept a code now: drop the entry and show why.
          _canApply = false;
          _error = referral;
        } else if (referral != null) {
          _referralError = referral;
        } else {
          _error = actionErrorText(l10n, e);
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// First-time onboarding only: a quiet link that expands into one flat, bordered code field.
  Widget _referralSection(AppLocalizations l10n, PrilaColors colors) {
    if (!_canApply) return const SizedBox.shrink();
    if (!_showReferral) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          key: const Key('referral-link'),
          onPressed: () => setState(() => _showReferral = true),
          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(48, 48), foregroundColor: colors.secondary),
          child: Text(l10n.obReferralLink),
        ),
      );
    }
    final errorBorder = OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: colors.danger));
    return TextField(
      key: const Key('referral-field'),
      controller: _referral,
      textCapitalization: TextCapitalization.characters,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: const [ReferralCodeFormatter()],
      onChanged: (_) {
        if (_referralError != null) setState(() => _referralError = null);
      },
      decoration: InputDecoration(
        hintText: l10n.obReferralHint,
        errorText: _referralError,
        errorMaxLines: 3,
        errorStyle: TextStyle(color: colors.danger),
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder.copyWith(borderSide: BorderSide(color: colors.danger, width: 1.6)),
        suffixIcon: IconButton(
          key: const Key('referral-clear'),
          tooltip: l10n.obReferralClear,
          icon: Icon(LucideIcons.x, size: 20, color: colors.muted),
          onPressed: _clearReferral,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final text = Theme.of(context).textTheme;
    final cities = ref.watch(openCitiesProvider).valueOrNull ?? const <OpenCity>[];
    final vehicles = {
      'bike': l10n.vehicleBike,
      'auto': l10n.vehicleAuto,
      'logistics': l10n.vehicleLogistics,
    };
    final allowed = cities.where((c) => c.slug == _city).expand((c) => c.services).toSet();
    final offered = vehicles.entries.where((e) => allowed.isEmpty || allowed.contains(e.key));
    final subtle = text.bodySmall?.copyWith(color: colors.muted);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.obDetailsTitle), actions: const [HelpIconButton(help: HelpContext.kyc())]),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DropdownButtonFormField<String>(
            key: ValueKey('city-$_city-${cities.length}'),
            initialValue: cities.any((c) => c.slug == _city) ? _city : null,
            decoration: InputDecoration(labelText: l10n.obCity),
            items: [for (final c in cities) DropdownMenuItem(value: c.slug, child: Text(c.name))],
            onChanged: (v) => setState(() {
              _city = v;
              final ok = cities.where((c) => c.slug == v).expand((c) => c.services).toSet();
              if (ok.isNotEmpty && !ok.contains(_vehicle)) _vehicle = null;
            }),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('veh-$_vehicle-$_city'),
            initialValue: offered.any((e) => e.key == _vehicle) ? _vehicle : null,
            decoration: InputDecoration(labelText: l10n.obVehicle),
            items: [for (final e in offered) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) => setState(() => _vehicle = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.obFullName, helperText: l10n.obFullNameNote, helperMaxLines: 2),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _pickDob,
            child: InputDecorator(
              decoration: InputDecoration(labelText: l10n.obDob, helperText: l10n.obDobNote),
              child: Text(_dob == null ? '—' : '${_dob!.day.toString().padLeft(2, '0')}/${_dob!.month.toString().padLeft(2, '0')}/${_dob!.year}'),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.obGender, style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final g in [('male', l10n.obMale), ('female', l10n.obFemale), ('other', l10n.obOther)])
                ChoiceChip(label: Text(g.$2), selected: _gender == g.$1, onSelected: (_) => setState(() => _gender = g.$1)),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.obGenderNote, style: subtle),
          const SizedBox(height: 16),
          _referralSection(l10n, colors),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: colors.danger)),
          ],
          const SizedBox(height: 16),
          PrilaPrimaryButton(label: l10n.obContinue, loading: _busy, onPressed: _ready ? _save : null),
        ],
      ),
    );
  }
}
