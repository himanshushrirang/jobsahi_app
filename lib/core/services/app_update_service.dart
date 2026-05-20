import 'dart:io';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../di/injection_container.dart';
import '../../shared/widgets/dialogs/update_dialog.dart';

class AppUpdateService {
  AppUpdateService._();

  static final AppUpdateService instance = AppUpdateService._();

  static const String _kLastUpdateCheckSession = 'last_update_check_session';

  // Remote Config Keys
  static const String _kLatestVersionKey = 'latest_version';
  static const String _kWhatsNewKey = 'whats_new';
  static const String _kForceUpdateKey = 'force_update';

  /// Initializes Remote Config with default values
  Future<void> initialize() async {
    final remoteConfig = FirebaseRemoteConfig.instance;
    await remoteConfig.setDefaults({
      _kLatestVersionKey: '1.0.0',
      _kWhatsNewKey: 'Bug fixes and performance improvements.',
      _kForceUpdateKey: false,
    });

    await remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(minutes: 1),
        minimumFetchInterval: const Duration(hours: 1),
      ),
    );
  }

  /// Checks if a new version is available and shows the update popup
  Future<void> checkForUpdate(
    BuildContext context, {
    bool forceShow = false,
  }) async {
    try {
      // 1. Check if already shown in this session (unless forceShow is true)
      if (!forceShow && await _isAlreadyCheckedInSession()) {
        return;
      }

      // 2. Fetch latest config from Firebase
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.fetchAndActivate();

      final latestVersion = remoteConfig.getString(_kLatestVersionKey);
      final whatsNew = remoteConfig.getString(_kWhatsNewKey);
      final isForceUpdate = remoteConfig.getBool(_kForceUpdateKey);

      // 3. Get current app version
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      debugPrint(
        'Update Check: Current: $currentVersion, Latest: $latestVersion',
      );

      // 4. Compare versions
      if (_isVersionGreater(latestVersion, currentVersion)) {
        if (context.mounted) {
          _showUpdatePopup(context, latestVersion, whatsNew, isForceUpdate);
        }
      }

      // 5. Mark as checked for this session
      await _markAsCheckedInSession();
    } catch (e) {
      debugPrint('Error checking for updates: $e');
    }
  }

  /// Robust version comparison: returns true if v1 > v2
  bool _isVersionGreater(String v1, String v2) {
    List<int> v1Parts = v1.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    List<int> v2Parts = v2.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    int maxLength = v1Parts.length > v2Parts.length
        ? v1Parts.length
        : v2Parts.length;

    for (int i = 0; i < maxLength; i++) {
      int p1 = i < v1Parts.length ? v1Parts[i] : 0;
      int p2 = i < v2Parts.length ? v2Parts[i] : 0;

      if (p1 > p2) return true;
      if (p1 < p2) return false;
    }
    return false;
  }

  void _showUpdatePopup(
    BuildContext context,
    String latestVersion,
    String whatsNew,
    bool isForceUpdate,
  ) {
    showModalBottomSheet(
      context: context,
      isDismissible: !isForceUpdate,
      enableDrag: !isForceUpdate,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => UpdateDialog(
        latestVersion: latestVersion,
        whatsNew: whatsNew,
        isForceUpdate: isForceUpdate,
        onUpdate: () => _openStore(),
      ),
    );
  }

  Future<void> _openStore() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final packageName = packageInfo.packageName;

    Uri url;
    if (Platform.isAndroid) {
      url = Uri.parse("market://details?id=$packageName");
    } else if (Platform.isIOS) {
      // Note: For iOS, you'd usually need the Apple App ID
      // url = Uri.parse("https://apps.apple.com/app/idYOUR_APP_ID");
      url = Uri.parse("https://apps.apple.com/app/$packageName");
    } else {
      return;
    }

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      // Fallback to browser if market link fails
      if (Platform.isAndroid) {
        url = Uri.parse(
          "https://play.google.com/store/apps/details?id=$packageName",
        );
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        }
      }
    }
  }

  Future<bool> _isAlreadyCheckedInSession() async {
    // We'll use a static variable or a short-lived flag to track session check
    // For simplicity, we can use a timestamp and check if it was within the last 4 hours
    // Or just a boolean that lasts as long as the app is in memory.
    return _sessionChecked;
  }

  static bool _sessionChecked = false;

  Future<void> _markAsCheckedInSession() async {
    _sessionChecked = true;
  }
}
