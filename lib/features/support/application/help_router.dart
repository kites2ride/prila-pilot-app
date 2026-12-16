import 'package:flutter/material.dart';
import 'package:pilot/features/auth/presentation/login_help_sheet.dart';
import 'package:pilot/features/support/domain/help_context.dart';
import 'package:pilot/features/support/presentation/active_ride_help_sheet.dart';
import 'package:pilot/features/support/presentation/support_page.dart';

/// The single entry point for every Help button in the pilot app. Decides what opens from a [HelpContext];
/// call/WhatsApp numbers always come from `supportConfigProvider` (`GET /public/support-config`).
///
/// There is no pilot ticket endpoint on the backend (only `/rider/support/tickets`), so no context offers
/// tickets: they all end in the helpline Call / WhatsApp actions.
abstract final class HelpRouter {
  static Future<void> open(
    BuildContext context,
    HelpContext help, {
    VoidCallback? onCustomerUnreachable,
    UriLauncher? launch,
  }) => openOn(
    Navigator.of(context),
    context,
    help,
    onCustomerUnreachable: onCustomerUnreachable,
    launch: launch,
  );

  /// Same as [open] for callers that already popped their own route (e.g. the login sheet's "more topics");
  /// [context] is only used to anchor bottom sheets.
  static Future<void> openOn(
    NavigatorState nav,
    BuildContext context,
    HelpContext help, {
    VoidCallback? onCustomerUnreachable,
    UriLauncher? launch,
  }) => switch (help) {
    PreLoginHelp() => LoginHelpSheet.show(context, launch: launch),
    ActiveRideHelp() => ActiveRideHelpSheet.show(
      context,
      onCustomerUnreachable: onCustomerUnreachable,
      launch: launch,
    ),
    GeneralHelp() || KycHelp() || RideHelp() => nav.push(
      MaterialPageRoute<void>(builder: (_) => SupportPage(helpContext: help, launch: launch)),
    ),
  };

  /// SOS while online but not on a trip: the same compact safety sheet, without a trip to flag.
  static Future<void> openSafety(BuildContext context, {UriLauncher? launch}) =>
      ActiveRideHelpSheet.show(context, launch: launch);
}
