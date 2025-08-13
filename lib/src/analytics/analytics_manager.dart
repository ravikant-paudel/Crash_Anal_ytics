import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_fire/firebase_exports.dart';
import 'package:flutter/foundation.dart' show FlutterError, kDebugMode;
import 'package:flutter/widgets.dart';

// Toggle firebase crashlyctics in debug mode
const bool enableFirebaseCrashlyticsInDebug = true;

class AnalyticsManager {
  final bool hasGms;
  bool _shouldEnableFirebaseCrashlyticsInDebug = enableFirebaseCrashlyticsInDebug;
  bool _isInitialized = false;

  FirebaseCrashlytics? _firebaseCrashlytics;
  FirebaseAnalytics? _firebaseAnalytics;

  Identifier? _analyticsIdentifier;

  AnalyticsManager({this.hasGms = true});

  @visibleForTesting
  AnalyticsManager.mock({
    this.hasGms = true,
    FirebaseCrashlytics? firebaseCrashlytics,
    FirebaseAnalytics? firebaseAnalytics,
    bool shouldEnableFirebaseCrashlyticsInDebug = enableFirebaseCrashlyticsInDebug,
  }) : _firebaseCrashlytics = firebaseCrashlytics,
       _firebaseAnalytics = firebaseAnalytics,
       _shouldEnableFirebaseCrashlyticsInDebug = shouldEnableFirebaseCrashlyticsInDebug;

  Future<void> init() async {
    if (!_isInitialized) {
      if (hasGms) {
        _firebaseAnalytics = _firebaseAnalytics ?? FirebaseAnalytics.instance;

        if (isMobile) {
          _firebaseCrashlytics = _firebaseCrashlytics ?? FirebaseCrashlytics.instance;
          await _firebaseCrashlytics?.setCrashlyticsCollectionEnabled(!kDebugMode || _shouldEnableFirebaseCrashlyticsInDebug);

          // Pass all uncaught errors from the framework to Crashlytics
          FlutterError.onError = (err) {
            if (err.library != 'SVG') {
              _firebaseCrashlytics?.recordFlutterError(err);
            }
          };
        }
      }
    }

    _isInitialized = true;
  }

  // /// Set data to identify users' crash report
  // Future<void> setCrashIdentifier(Identifier crashIdentifier) async {
  //   assert(crashIdentifier.mobile.isNotEmpty, 'User mobile cannot be empty');
  //   assert(crashIdentifier.userIdx.isNotEmpty, 'User idx cannot be empty');
  //   assert(crashIdentifier.userName.isNotEmpty, 'User name cannot be empty');
  //   assert(crashIdentifier.deviceId.isNotEmpty, 'Device ID cannot be empty');
  //
  //   if (hasGms) {
  //     final userId = '${crashIdentifier.userName} (${crashIdentifier.mobile})';
  //     await _firebaseCrashlytics?.setUserIdentifier(userId);
  //     await _firebaseCrashlytics?.setCustomKey('user_idx', crashIdentifier.userIdx);
  //     await _firebaseCrashlytics?.setCustomKey('user_name', crashIdentifier.userName);
  //     await _firebaseCrashlytics?.setCustomKey('device_id', crashIdentifier.deviceId);
  //   }
  // }

  /// Reset users' crash report identifier
  // Future<void> resetCrashIdentifier() async {
  //   if (hasGms && _firebaseCrashlytics.isNotNull) {
  //     await _firebaseCrashlytics!.setUserIdentifier('');
  //     await _firebaseCrashlytics!.setCustomKey('user_idx', '');
  //     await _firebaseCrashlytics!.setCustomKey('user_name', '');
  //     await _firebaseCrashlytics!.setCustomKey('device_id', '');
  //   }
  // }

  /// Set data to identify users' analytics report
  Future<void> setAnalyticsIdentifier(Identifier analyticsIdentifier) async {
    assert(analyticsIdentifier.mobile.isNotEmpty, 'User mobile cannot be empty');
    assert(analyticsIdentifier.userIdx.isNotEmpty, 'User idx cannot be empty');
    assert(analyticsIdentifier.userName.isNotEmpty, 'User name cannot be empty');
    assert(analyticsIdentifier.deviceId.isNotEmpty, 'Device ID cannot be empty');

    _analyticsIdentifier = analyticsIdentifier;

    if (hasGms) {
      final userId = '${analyticsIdentifier.userName} (${analyticsIdentifier.mobile})';
      await _firebaseAnalytics?.setUserId(id: userId);
      await _firebaseAnalytics?.setUserProperty(name: 'user_idx', value: analyticsIdentifier.userIdx);
      await _firebaseAnalytics?.setUserProperty(name: 'user_name', value: analyticsIdentifier.userName);
      // await _firebaseAnalytics?.setUserProperty(name: 'device_id', value: analyticsIdentifier.deviceId);
    }

    // await _facebookAppEvents?.setUserData(email: analyticsIdentifier.email, phoneNumber: analyticsIdentifier.mobile);
  }

  /// Reset users' analytics report identifier
  Future<void> resetAnalyticsIdentifier() async {
    if (hasGms) {
      await _firebaseAnalytics?.setUserId(id: '');
      await _firebaseAnalytics?.setUserProperty(name: 'user_idx', value: '');
      await _firebaseAnalytics?.setUserProperty(name: 'user_name', value: '');
      await _firebaseAnalytics?.setUserProperty(name: 'device_id', value: '');
    }

    // await _facebookAppEvents?.clearUserData();
  }

  /*------------------------------ Crashlytics ------------------------------*/

  /// Crash the app
  void crashApp() {
    if (kDebugMode && hasGms) {
      _firebaseCrashlytics?.crash();
    }
  }

  /// Log custom crashes/exceptions not caught by crashlytics automatically. For eg. exceptions
  ///
  /// Firebase :
  ///   8 recent logs are sent to the server
  ///   App restart is required to sync the log in the console
  ///   Rest of logs are discarded
  Future<void> recordError(dynamic message, {StackTrace? stackTrace, bool fatal = false, dynamic reason}) async {
    if (hasGms) await _firebaseCrashlytics?.recordError(message, stackTrace, printDetails: false, fatal: fatal, reason: reason);
  }

  /*------------------------------ Analytics ------------------------------*/

  /// Toggle if users want their data to be collected for analytics
  Future<void> toggleOptIn({required bool optIn}) async {
    if (hasGms) await _firebaseAnalytics?.setAnalyticsCollectionEnabled(optIn);
  }

  /// Log custom events for analytics
  ///
  /// [name] : Name of the event
  ///
  /// [eventParameters] : Any additional information about the event
  Future<void> logEvent({required String name, Map<String, dynamic>? eventParameters}) async {
    assert(name.isNotEmpty, 'Name should not be empty');
    if (hasGms) {
      await _firebaseAnalytics?.logEvent(
        name: 'K_$name',
        parameters: {
          if (eventParameters.isNotNull) ...eventParameters!,
          if (_analyticsIdentifier.isNotNull) ..._analyticsIdentifier!.toJson(keyPrefix: 'up_'),
        },
      );
    }

    // await _facebookAppEvents?.logEvent(name, parameters: eventParameters);
  }

  /// Enables logging events to Facebook
  // Future<void> setFacebookTracking({required bool enabled}) async {
  //   await _facebookAppEvents?.setTracking(enabled: enabled);
  // }

  /// Logs the standard `app_open` event.
  ///
  /// See: https://firebase.google.com/docs/reference/android/com/google/firebase/analytics/FirebaseAnalytics.Event.html#APP_OPEN
  Future<void> logAppOpen() async {
    if (hasGms) await _firebaseAnalytics?.logAppOpen();
  }

  @visibleForTesting
  bool get isInitialized => _isInitialized;
}
