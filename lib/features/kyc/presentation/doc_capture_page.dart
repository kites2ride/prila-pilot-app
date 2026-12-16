import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pilot/core/errors/app_failure.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/empty_error_states.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/kyc/data/kyc_repository.dart';
import 'package:pilot/l10n/app_localizations.dart';

/// Camera-first capture for one document: framing tips, one or two photos, and the typed fields.
/// Photos are resized on the phone (max 1280 px wide, JPEG 80%) so they upload on weak 4G.
class DocCapturePage extends ConsumerStatefulWidget {
  const DocCapturePage({super.key, required this.docId});
  final String docId;

  @override
  ConsumerState<DocCapturePage> createState() => _DocCapturePageState();
}

class _DocCapturePageState extends ConsumerState<DocCapturePage> {
  final _picker = ImagePicker();
  final _controllers = <String, TextEditingController>{};
  File? _front;
  File? _back;
  // Keys of photos already uploaded in a failed attempt: a retry only re-sends the one that failed.
  String? _frontKey;
  String? _backKey;
  var _filled = false;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctl(String key) => _controllers.putIfAbsent(key, () => TextEditingController());

  Future<void> _pick({required bool front, required KycDoc doc}) async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(doc.hint, style: Theme.of(ctx).textTheme.bodyMedium)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.obTakePhoto),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.obFromGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final x = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
        preferredCameraDevice: doc.camera == 'selfie' ? CameraDevice.front : CameraDevice.rear,
      );
      if (x == null || !mounted) return;
      setState(() {
        if (front) {
          _front = File(x.path);
          _frontKey = null; // a new photo must be uploaded again
        } else {
          _back = File(x.path);
          _backKey = null;
        }
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _pickDate(DocField f) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 365)),
      firstDate: now,
      lastDate: DateTime(now.year + 40),
    );
    if (d != null) {
      _ctl(f.key).text = '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      setState(() {});
    }
  }

  bool _ready(KycDoc doc) =>
      !_busy &&
      _front != null &&
      (doc.sides == 1 || _back != null) &&
      doc.fields.where((f) => f.required).every((f) => _ctl(f.key).text.trim().isNotEmpty);

  Future<void> _save(KycDoc doc) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(kycRepositoryProvider);
      // Each side remembers its key as soon as it uploads. If one fails we keep the other and never
      // save half a document; Save again re-sends only the failed photo.
      Future<void> up(File f, void Function(String) keep) async => keep(await repo.uploadPhoto(f));
      final results = await Future.wait([
        if (_frontKey == null) up(_front!, (k) => _frontKey = k).then((_) => true).catchError((_) => false),
        if (doc.sides == 2 && _backKey == null) up(_back!, (k) => _backKey = k).then((_) => true).catchError((_) => false),
      ]);
      if (results.contains(false) || _frontKey == null || (doc.sides == 2 && _backKey == null)) {
        if (mounted) setState(() => _error = AppLocalizations.of(context).obUploadPartial);
        return;
      }
      await repo.saveDocument(
        doc.id,
        key: _frontKey!,
        backKey: doc.sides == 2 ? _backKey : null,
        meta: {for (final f in doc.fields) f.key: _ctl(f.key).text.trim()},
      );
      ref.invalidate(kycStatusProvider);
      if (mounted) context.pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e is AppFailure ? e.message : AppLocalizations.of(context).uploadFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(kycStatusProvider);
    final doc = async.valueOrNull?.documents.where((d) => d.id == widget.docId).firstOrNull;
    if (doc == null) {
      // Loading shows a spinner; offline shows Retry; a document this vehicle does not need shows a message.
      return Scaffold(
        appBar: AppBar(),
        body: async.isLoading
            ? const Center(child: CircularProgressIndicator())
            : ErrorState(
                message: async.hasError ? l10n.errorGeneric : l10n.obDocUnavailable,
                onRetry: async.hasError ? () => ref.invalidate(kycStatusProvider) : () => context.pop(),
              ),
      );
    }
    if (!_filled) {
      _filled = true;
      doc.meta.forEach((k, v) => _ctl(k).text = v);
    }

    return Scaffold(
      appBar: AppBar(title: Text(doc.label)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: colors.subtle, borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lightbulb_outline, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(doc.hint, style: text.bodyMedium)),
              ],
            ),
          ),
          if (doc.needsAction && doc.rejectReason != null) ...[
            const SizedBox(height: 12),
            Text(l10n.obSentBack(doc.rejectReason!), style: TextStyle(color: colors.danger, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 16),
          _PhotoBox(
            label: doc.sides == 2 ? l10n.obFront : doc.label,
            file: _front,
            enabled: !_busy,
            onTap: () => _pick(front: true, doc: doc),
            retake: l10n.obRetake,
          ),
          if (doc.sides == 2) ...[
            const SizedBox(height: 12),
            _PhotoBox(label: l10n.obBack, file: _back, enabled: !_busy, onTap: () => _pick(front: false, doc: doc), retake: l10n.obRetake),
          ],
          const SizedBox(height: 16),
          for (final f in doc.fields) ...[
            if (f.type == 'date')
              InkWell(
                onTap: _busy ? null : () => _pickDate(f),
                child: InputDecorator(
                  decoration: InputDecoration(labelText: f.label),
                  child: Text(_ctl(f.key).text.isEmpty ? '—' : _ctl(f.key).text),
                ),
              )
            else
              TextField(
                controller: _ctl(f.key),
                enabled: !_busy,
                keyboardType: f.type == 'year' ? TextInputType.number : TextInputType.text,
                textCapitalization: TextCapitalization.characters,
                maxLength: f.type == 'year' ? 4 : 40,
                decoration: InputDecoration(labelText: f.label, helperText: f.hint, counterText: ''),
                onChanged: (_) => setState(() {}),
              ),
            const SizedBox(height: 12),
          ],
          if (_error != null) Text(_error!, style: TextStyle(color: colors.danger)),
          const SizedBox(height: 8),
          PrilaPrimaryButton(
            label: _busy ? l10n.obSaving : l10n.obSaveDoc,
            loading: _busy,
            onPressed: _ready(doc) ? () => _save(doc) : null,
          ),
        ],
      ),
    );
  }
}

class _PhotoBox extends StatelessWidget {
  const _PhotoBox({required this.label, required this.file, required this.enabled, required this.onTap, required this.retake});
  final String label;
  final File? file;
  final bool enabled;
  final VoidCallback onTap;
  final String retake;

  @override
  Widget build(BuildContext context) {
    final colors = context.prilaColors;
    final f = file;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: enabled ? onTap : null,
      child: Container(
        height: 170,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: f == null ? colors.border : colors.pickup, width: f == null ? 1 : 2),
        ),
        child: f == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.photo_camera_outlined, size: 32),
                  const SizedBox(height: 8),
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(f, fit: BoxFit.cover),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(999)),
                      child: Text(retake, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
