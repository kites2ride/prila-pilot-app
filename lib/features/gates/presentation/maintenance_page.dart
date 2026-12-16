import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/config/bootstrap_provider.dart';
import 'package:pilot/core/theme/prila_theme.dart';
import 'package:pilot/core/widgets/prila_primary_button.dart';
import 'package:pilot/features/gates/presentation/gate_icon.dart';
import 'package:pilot/l10n/app_localizations.dart';

class MaintenancePage extends ConsumerWidget {
  const MaintenancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cfg = ref.watch(bootstrapProvider).valueOrNull;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const GateIcon(Icons.build_outlined),
              const SizedBox(height: 24),
              Text(
                l10n.maintenanceTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                (cfg?.maintenanceMessage?.trim().isNotEmpty ?? false) ? cfg!.maintenanceMessage! : l10n.maintenanceFallback,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: context.prilaColors.secondary, height: 1.4),
              ),
              const SizedBox(height: 24),
              PrilaPrimaryButton(
                label: l10n.retry,
                onPressed: () => ref.read(bootstrapProvider.notifier).refresh(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
