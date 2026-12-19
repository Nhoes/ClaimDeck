import 'package:flutter/material.dart';

import '../../../core/services/link_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../injection_container.dart';
import '../data/update_repository.dart';

/// Checks the API for a newer build and shows the matching dialog.
///
/// [silent] (app start) shows nothing when up to date or when the check fails.
Future<void> checkForUpdate(BuildContext context, {bool silent = false}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  if (!silent) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.updateChecking)));
  }
  final result = await sl<UpdateRepository>().check();
  // The API decides about forced updates; Play knows if a newer build is live.
  final onPlay = await sl<LinkService>().playUpdateAvailable();
  if (!context.mounted) return;
  result.fold(
    (_) {
      if (onPlay) {
        messenger.hideCurrentSnackBar();
        _showDialog(context, required: false);
      } else if (!silent) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.updateCheckFailed)));
      }
    },
    (kind) {
      messenger.hideCurrentSnackBar();
      if (kind == UpdateKind.none && !onPlay) {
        if (!silent) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.updateNone)));
        }
        return;
      }
      _showDialog(context, required: kind == UpdateKind.required);
    },
  );
}

void _showDialog(BuildContext context, {required bool required}) {
  final l10n = context.l10n;
  showDialog<void>(
    context: context,
    barrierDismissible: !required,
    builder: (ctx) => PopScope(
      canPop: !required,
      child: AlertDialog(
        icon: const Icon(Icons.system_update_rounded, size: 36),
        title: Text(
            required ? l10n.updateRequiredTitle : l10n.updateAvailableTitle),
        content:
            Text(required ? l10n.updateRequiredBody : l10n.updateAvailableBody),
        actions: [
          if (!required)
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: Text(l10n.later)),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () async {
              await sl<LinkService>().startUpdate();
              if (!required && ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(l10n.updateNow),
          ),
        ],
      ),
    ),
  );
}
