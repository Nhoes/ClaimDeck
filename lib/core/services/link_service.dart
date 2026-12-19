import 'dart:io' show Platform;

import 'package:in_app_update/in_app_update.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_config.dart';

/// Opens reward links, store pages and web pages.
class LinkService {
  LinkService(this._review);
  final InAppReview _review;

  /// Opens a reward link outside the app so Match Masters (or the store) can
  /// handle it. Returns false when nothing could open it.
  Future<bool> openExternal(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Opens a web page (privacy policy) in an in-app browser tab.
  Future<bool> openInApp(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    } catch (_) {
      return openExternal(uri);
    }
  }

  /// Store listing of this app (rating + updates).
  Future<bool> openStoreListing() async {
    try {
      if (Platform.isIOS && AppConfig.appStoreId.isEmpty) return false;
      await _review.openStoreListing(
        appStoreId: AppConfig.appStoreId.isEmpty ? null : AppConfig.appStoreId,
      );
      return true;
    } catch (_) {
      if (Platform.isAndroid) {
        return openExternal(Uri.parse(
          'https://play.google.com/store/apps/details?id=${AppConfig.androidPackageId}',
        ));
      }
      return false;
    }
  }

  /// Whether Google Play has a newer version. False when not installed by Play.
  Future<bool> playUpdateAvailable() async {
    if (!Platform.isAndroid) return false;
    try {
      final info = await InAppUpdate.checkForUpdate();
      return info.updateAvailability == UpdateAvailability.updateAvailable;
    } catch (_) {
      return false;
    }
  }

  /// Updates inside the app through Google Play, or opens the store listing
  /// when Play can't do that. A user who cancels Play's screen stays put.
  Future<void> startUpdate() async {
    if (Platform.isAndroid) {
      try {
        final info = await InAppUpdate.checkForUpdate();
        if (info.immediateUpdateAllowed) {
          final result = await InAppUpdate.performImmediateUpdate();
          if (result != AppUpdateResult.inAppUpdateFailed) return;
        }
      } catch (_) {}
    }
    await openStoreListing();
  }

  /// Shows the native rating sheet when the OS allows it, otherwise the store.
  /// The OS quota-limits the sheet, so buttons call [openStoreListing].
  Future<void> requestInAppReview() async {
    try {
      if (await _review.isAvailable()) {
        await _review.requestReview();
      }
    } catch (_) {}
  }
}
