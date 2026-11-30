import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/locale/locale_controller.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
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
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    try {
      final p = (await ref.read(kycRepositoryProvider).fetchStatus()).profile;
      if (!mounted) return;
      setState(() {
        _name.text = p.name ?? '';
        _city = p.citySlug;
        _vehicle = p.vehicleType;
        _gender = p.gender;
        _dob = p.dob == null ? null : DateTime.tryParse(p.dob!);
        _referral.text = p.referralCode ?? '';
        _showReferral = _referral.text.isNotEmpty;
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

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(kycRepositoryProvider).saveProfile(
            language: ref.read(localeProvider)?.languageCode ?? 'en',
            citySlug: _city!,
            vehicleType: _vehicle!,
            name: _name.text.trim(),
            dob: _ymd(_dob!),
            gender: _gender!,
            referralCode: _referral.text.trim(),
          );
      if (mounted) context.go('/kyc');
    } catch (e) {
      if (mounted) setState(() => _error = e is AppFailure ? e.message : AppLocalizations.of(context).errorGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
      'parcel': l10n.vehicleParcel,
      'logistics': l10n.vehicleLogistics,
    };
    final allowed = cities.where((c) => c.slug == _city).expand((c) => c.services).toSet();
    final offered = vehicles.entries.where((e) => allowed.isEmpty || allowed.contains(e.key));
    final subtle = text.bodySmall?.copyWith(color: colors.muted);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.obDetailsTitle)),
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
          if (!_showReferral)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => setState(() => _showReferral = true), child: Text(l10n.obReferralLink)),
            )
          else
            TextField(
              controller: _referral,
              textCapitalization: TextCapitalization.characters,
              maxLength: 12,
              decoration: InputDecoration(labelText: l10n.obReferralHint),
            ),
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
