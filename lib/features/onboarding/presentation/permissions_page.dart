import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pilot/core/storage/secure_store.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/l10n/app_localizations.dart';

class PermissionsPage extends ConsumerWidget {
  const PermissionsPage({super.key});

  Future<void> _allow(WidgetRef ref, BuildContext context) async {
    await Permission.locationWhenInUse.request();
    await Permission.notification.request();
    await ref.read(secureStoreProvider).write(SecureStore.permissionsDoneKey, '1');
    if (context.mounted) context.go('/login');
  }

  Future<void> _skip(WidgetRef ref, BuildContext context) async {
    await ref.read(secureStoreProvider).write(SecureStore.permissionsDoneKey, '1');
    if (context.mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.prilaColors;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(shape: BoxShape.circle, color: colors.subtle),
                child: Icon(Icons.location_on_outlined, size: 30, color: colors.primary),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.permissionsTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.permissionsBody,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colors.secondary, height: 1.4),
              ),
              const Spacer(),
              PrilaPrimaryButton(label: l10n.allowPermissions, onPressed: () => _allow(ref, context)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => _skip(ref, context),
                  style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48), foregroundColor: colors.secondary),
                  child: Text(l10n.skipForNow),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
