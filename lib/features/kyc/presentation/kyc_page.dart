import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pilot/core/config/bootstrap_models.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_gradient_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// KYC form. Document list is server-driven (bootstrap kycDocuments per vehicle).
/// After a rejection it opens prefilled; documents the admin marked as wrong are
/// highlighted and must be uploaded again. The rest stay on the server and are
/// kept on re-apply, so only the wrong ones are needed (also after a reinstall).
class KycPage extends ConsumerStatefulWidget {
  const KycPage({super.key});

  @override
  ConsumerState<KycPage> createState() => _KycPageState();
}

class _KycPageState extends ConsumerState<KycPage> {
  final _name = TextEditingController();
  final _vehicleNumber = TextEditingController();
  var _vehicleType = 'bike';
  final _docs = <String, String>{}; // docId → private storage key (uploaded now)
  var _onServer = <String>{}; // kept from the last submission (not marked wrong)
  var _rejected = <String>{};
  String? _uploadingDoc;
  var _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    final repo = ref.read(kycRepositoryProvider);
    try {
      final s = await repo.fetchStatus();
      if (!mounted) return;
      if (s.isPending || s.isApproved) {
        context.go(s.isApproved ? '/home' : '/kyc-review');
        return;
      }
      setState(() {
        _name.text = s.name ?? _name.text;
        _vehicleNumber.text = s.vehicleNumber ?? _vehicleNumber.text;
        _vehicleType = s.vehicleType ?? _vehicleType;
        _rejected = s.rejectedDocs.toSet();
        // Server keeps these on re-apply; only the wrong ones need a new upload.
        _onServer = s.isRejected ? s.uploadedDocs.toSet().difference(_rejected) : <String>{};
      });
    } catch (_) {
      // Offline / first run: start with an empty form.
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _vehicleNumber.dispose();
    super.dispose();
  }

  List<KycDocDef> _docDefs() {
    final cfg = ref.watch(bootstrapProvider).valueOrNull ?? BootstrapConfig.safeDefaults();
    return cfg.kycDocsFor(_vehicleType);
  }

  Future<void> _pick(String docId) async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 2000);
    if (file == null) return;
    setState(() {
      _uploadingDoc = docId;
      _error = null;
    });
    try {
      final key = await ref.read(kycRepositoryProvider).uploadDocument(file: File(file.path));
      if (!mounted) return;
      setState(() {
        _docs[docId] = key;
        _rejected.remove(docId);
      });
    } catch (e) {
      if (mounted) setState(() => _error = AppLocalizations.of(context).uploadFailed);
    } finally {
      if (mounted) setState(() => _uploadingDoc = null);
    }
  }

  bool _has(String docId) => _docs.containsKey(docId) || _onServer.contains(docId);

  bool _complete(List<KycDocDef> defs) =>
      _name.text.trim().length >= 2 &&
      _vehicleNumber.text.trim().length >= 4 &&
      defs.where((d) => d.required).every((d) => _has(d.id) && !_rejected.contains(d.id));

  Future<void> _submit(List<KycDocDef> defs) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final allowed = defs.map((d) => d.id).toSet();
      await ref.read(kycRepositoryProvider).submit(
            name: _name.text.trim(),
            vehicleType: _vehicleType,
            vehicleNumber: _vehicleNumber.text.trim(),
            documents: {
              for (final e in _docs.entries)
                if (allowed.contains(e.key)) e.key: e.value,
            },
          );
      if (!mounted) return;
      context.go('/kyc-review');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = switch (e) {
          AppFailure(code: 'KYC_DOCS_MISSING') => l10n.kycDocsMissing,
          AppFailure(code: 'KYC_PENDING') => l10n.kycPendingMessage,
          AppFailure(:final message) => message,
          _ => l10n.errorGeneric,
        };
      });
      // Already under review / approved on the server → show the right screen.
      if (e is AppFailure && (e.code == 'KYC_PENDING' || e.code == 'KYC_APPROVED')) {
        context.go('/kyc-review');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final defs = _docDefs();
    final vehicles = {
      'bike': l10n.vehicleBike,
      'auto': l10n.vehicleAuto,
      'parcel': l10n.vehicleParcel,
      'logistics': l10n.vehicleLogistics,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.kycTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(l10n.kycSubtitle),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.nameHint),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(_vehicleType),
            initialValue: _vehicleType,
            decoration: InputDecoration(labelText: l10n.vehicleType),
            items: [
              for (final e in vehicles.entries) DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _vehicleType = v ?? 'bike'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _vehicleNumber,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l10n.vehicleNumber, helperText: l10n.vehicleNumberHint),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          for (final d in defs)
            _DocRow(
              label: d.label,
              status: _rejected.contains(d.id)
                  ? l10n.uploadAgain
                  : _has(d.id)
                      ? l10n.docUploaded
                      : (d.required ? l10n.docRequired : l10n.docOptional),
              state: _rejected.contains(d.id)
                  ? _DocState.rejected
                  : _has(d.id)
                      ? _DocState.done
                      : _DocState.missing,
              uploading: _uploadingDoc == d.id,
              buttonLabel: l10n.upload,
              onUpload: _uploadingDoc != null || _submitting ? null : () => _pick(d.id),
              danger: colors.danger,
              ok: colors.pickup,
            ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: colors.danger)),
          ],
          const SizedBox(height: 16),
          PrilaGradientButton(
            label: l10n.submitKyc,
            loading: _submitting,
            onPressed: _complete(defs) && _uploadingDoc == null && !_submitting ? () => _submit(defs) : null,
          ),
        ],
      ),
    );
  }
}

enum _DocState { missing, done, rejected }

class _DocRow extends StatelessWidget {
  const _DocRow({
    required this.label,
    required this.status,
    required this.state,
    required this.uploading,
    required this.buttonLabel,
    required this.onUpload,
    required this.danger,
    required this.ok,
  });

  final String label;
  final String status;
  final _DocState state;
  final bool uploading;
  final String buttonLabel;
  final VoidCallback? onUpload;
  final Color danger;
  final Color ok;

  @override
  Widget build(BuildContext context) {
    final rejected = state == _DocState.rejected;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: rejected
          ? BoxDecoration(
              border: Border.all(color: danger.withValues(alpha: .6)),
              borderRadius: BorderRadius.circular(12),
              color: danger.withValues(alpha: .06),
            )
          : null,
      child: ListTile(
        leading: Icon(
          switch (state) {
            _DocState.done => Icons.check_circle,
            _DocState.rejected => Icons.error_outline,
            _DocState.missing => Icons.upload_file_outlined,
          },
          color: switch (state) {
            _DocState.done => ok,
            _DocState.rejected => danger,
            _DocState.missing => null,
          },
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(status, style: rejected ? TextStyle(color: danger, fontWeight: FontWeight.w600) : null),
        trailing: uploading
            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
            : TextButton(onPressed: onUpload, child: Text(buttonLabel)),
      ),
    );
  }
}
