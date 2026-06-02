// ============================================================
//  notification_service.dart  –  FIXED VERSION
//  All 4 errors corrected:
//
//  ERROR 1 (line 92): initialize() needs 'settings' as POSITIONAL arg, not named
//  ERROR 2 (line 93): onDidReceiveNotificationResponse is correct but
//                     the overall call structure was wrong
//  ERROR 3 (line 123): show() needs 'id' as POSITIONAL, not named
//  ERROR 4 (line 124): show() all 4 args are POSITIONAL
//  ERROR 5 (line 215): cancel() takes POSITIONAL int, not named 'id:'
//
//  pubspec.yaml — add these two:
//    flutter_local_notifications: ^17.2.4
//    timezone: ^0.9.4
//
//  AndroidManifest.xml — add inside <manifest>:
//    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
//    <uses-permission android:name="android.permission.VIBRATE"/>
//    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  // Private constructor – nobody can do  NotificationService()  by mistake
  NotificationService._();

  // One single shared object for the whole app (singleton pattern)
  static final NotificationService instance = NotificationService._();

  // The main plugin object that talks to Android/iOS
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // Guard so we don't initialize twice
  bool _initialized = false;

  // ── Android notification channel ──────────────────────────
  // A "channel" is like a category for notifications on Android 8+
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'cricflow_channel',       // unique id
    'CricFlow Alerts',        // name shown in phone settings
    description: 'Live scores, match alerts, and cricket news.',
    importance:      Importance.high,
    playSound:       true,
    enableVibration: true,
  );

  // ── Notification appearance (reused every time we send one) ──
  // NOTE: AndroidNotificationDetails is NOT a const constructor
  //       so we use  static final  instead of  static const
  static final NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'cricflow_channel',
      'CricFlow Alerts',
      channelDescription: 'Live scores, match alerts, and cricket news.',
      importance:       Importance.high,
      priority:         Priority.high,
      icon:             '@mipmap/ic_launcher',
      color:            const Color(0xFF1AFF8C),   // accent green
      enableVibration:  true,
      playSound:        true,
      styleInformation: const BigTextStyleInformation(''),
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  // ─────────────────────────────────────────────────────────
  // INITIALIZE  –  call once in main() before runApp()
  // ─────────────────────────────────────────────────────────
  Future<void> init() async {
    if (_initialized) return;   // already done, skip

    // Load timezone data (needed by the package even for instant notifications)
    tz_data.initializeTimeZones();

    // Android: use the app launcher icon for notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS: ask the user for permission when the app first opens
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Combine both platform settings into one object
    const settings = InitializationSettings(
      android: androidSettings,
      iOS:     iosSettings,
    );

    // ✅ FIX 1 & 2: initialize() first argument is POSITIONAL (no "settings:" label)
    //    Old broken code:   _plugin.initialize(settings: settings, ...)
    //    Fixed code below:  _plugin.initialize(settings, ...)
    await _plugin.initialize(
      settings,                                        // ← POSITIONAL, no label
      onDidReceiveNotificationResponse: _onTap,        // ← named (this one is fine)
    );

    // Create the Android channel so our notifications appear correctly
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    _initialized = true;
  }

  // ─────────────────────────────────────────────────────────
  // REQUEST PERMISSION  –  call on first app launch
  // ─────────────────────────────────────────────────────────
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ?? false;
    return granted;
  }

  // ─────────────────────────────────────────────────────────
  // SHOW  –  the core method that sends one notification
  // ─────────────────────────────────────────────────────────
  Future<void> show({
    required int    id,
    required String title,
    required String body,
    String?         payload,
  }) async {
    // ✅ FIX 3 & 4: show() takes 4 POSITIONAL arguments then one optional named
    //    Old broken code:   _plugin.show(settings, callback)
    //    Fixed code below:  _plugin.show(id, title, body, details)
    await _plugin.show(
      id,        // ← POSITIONAL arg 1: unique notification number
      title,     // ← POSITIONAL arg 2: bold heading
      body,      // ← POSITIONAL arg 3: message text
      _details,  // ← POSITIONAL arg 4: how it looks
      payload: payload,   // ← named optional: data passed back when user taps
    );
  }

  // ─────────────────────────────────────────────────────────
  // CONVENIENCE METHODS  –  pre-built notifications for CricFlow
  // ─────────────────────────────────────────────────────────

  // 🏏 Wicket fell!
  Future<void> wicketAlert({
    required String bowler,
    required String batsman,
    required String score,
  }) async {
    await show(
      id:      1001,
      title:   '🏏 WICKET! $batsman is OUT',
      body:    '$bowler takes the wicket.  Score: $score',
      payload: 'wicket',
    );
  }

  // 🔵 Boundary hit
  Future<void> boundaryAlert({
    required String batsman,
    required String type,    // 'FOUR' or 'SIX'
    required String score,
  }) async {
    await show(
      id:      1002,
      title:   type == 'SIX'
          ? '💥 SIX! $batsman hits a maximum!'
          : '🔵 FOUR! $batsman hits a boundary!',
      body:    'Score: $score',
      payload: 'boundary',
    );
  }

  // 🏟 Match started
  Future<void> matchStartAlert({
    required String teamA,
    required String teamB,
  }) async {
    await show(
      id:      1003,
      title:   '🏟 Match Started!',
      body:    '$teamA vs $teamB is LIVE now!',
      payload: 'match_start',
    );
  }

  // ✅ Match over
  Future<void> matchResultAlert({required String result}) async {
    await show(
      id:      1004,
      title:   '✅ Match Over!',
      body:    result,
      payload: 'match_result',
    );
  }

  // 📊 Score update
  Future<void> scoreUpdate({
    required String teamA,
    required String teamB,
    required String scoreA,
    required String scoreB,
  }) async {
    await show(
      id:      1005,
      title:   '$teamA vs $teamB — Live Update',
      body:    '$teamA: $scoreA  |  $teamB: $scoreB',
      payload: 'score_update',
    );
  }

  // 📰 Breaking news
  Future<void> newsAlert({required String headline}) async {
    await show(
      id:      1006,
      title:   '📰 Cricket News',
      body:    headline,
      payload: 'news',
    );
  }

  // ─────────────────────────────────────────────────────────
  // CANCEL helpers
  // ─────────────────────────────────────────────────────────

  // Cancel ALL notifications (e.g. when user logs out)
  Future<void> cancelAll() => _plugin.cancelAll();

  // ✅ FIX 5: cancel() takes POSITIONAL int, NOT named 'id:'
  //    Old broken:  _plugin.cancel(id: someId)
  //    Fixed below: _plugin.cancel(someId)
  Future<void> cancel(int id) => _plugin.cancel(id);   // ← POSITIONAL

  // ─────────────────────────────────────────────────────────
  // TAP HANDLER  –  called when user taps a notification
  // ─────────────────────────────────────────────────────────
  void _onTap(NotificationResponse response) {
    // response.payload is the string we passed to show()
    debugPrint('Notification tapped — payload: ${response.payload}');

    // You can add navigation here later using a global navigator key:
    // Example:
    //   if (response.payload == 'match_start') {
    //     navigatorKey.currentState?.push(
    //       MaterialPageRoute(builder: (_) => const HomeScreen()),
    //     );
    //   }
  }
}