import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

enum ReminderEnableStatus {
  scheduled,
  permissionDenied,
  unsupported,
}

/// 100% client-side, zero-backend On-Device Daily Shlok Notification Service.
/// Uses native OS calendar triggers (iOS UNCalendarNotificationTrigger / Android AlarmManager
/// inexactAllowWhileIdle) so daily reminders consume zero background battery or CPU.
class ReminderService {
  ReminderService._();
  static final ReminderService instance = ReminderService._();

  static const int _dailyNotificationId = 108;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  bool _timeZonesLoaded = false;

  Future<bool> init() async {
    if (kIsWeb) return false;
    if (_initialized) return true;
    try {
      if (!_timeZonesLoaded) {
        tz_data.initializeTimeZones();
        _configureLocalOffsetZone();
        _timeZonesLoaded = true;
      }

      const androidSettings = AndroidInitializationSettings('ic_stat_gita');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
        macOS: iosSettings,
      );
      await _plugin.initialize(settings);
      _initialized = true;
      return true;
    } catch (e) {
      // Fallback in case OEM Android lookups prefer @mipmap/ic_launcher
      try {
        const fallbackSettings = InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        );
        await _plugin.initialize(fallbackSettings);
        _initialized = true;
        return true;
      } catch (inner) {
        debugPrint('ReminderService init skipped: $inner (after $e)');
        return false;
      }
    }
  }

  void _configureLocalOffsetZone() {
    final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == offsetMs) {
        tz.setLocalLocation(loc);
        return;
      }
    }
    tz.setLocalLocation(tz.UTC);
  }

  Future<bool> requestPermission() async {
    final ready = await init();
    if (!ready) return false;
    try {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final granted = await ios.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }

      final macos = _plugin.resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>();
      if (macos != null) {
        final granted = await macos.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }

      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final requested = await android.requestNotificationsPermission();
        if (requested == true) return true;
        final alreadyEnabled = await android.areNotificationsEnabled();
        return alreadyEnabled ?? (requested ?? true);
      }
      return true;
    } catch (e) {
      debugPrint('ReminderService permission error: $e');
      return false;
    }
  }

  /// Computes the next local [hour]:[minute] using native Dart [DateTime]
  /// and converts via UTC so DST and half-hour/45-minute zones never drift.
  tz.TZDateTime _nextInstanceOfLocalTime(int hour, int minute) {
    final nowLocal = DateTime.now();
    var targetLocal = DateTime(
      nowLocal.year,
      nowLocal.month,
      nowLocal.day,
      hour,
      minute,
    );
    if (!targetLocal.isAfter(nowLocal)) {
      targetLocal = targetLocal.add(const Duration(days: 1));
    }
    return tz.TZDateTime.from(targetLocal.toUtc(), tz.local);
  }

  /// Requests permission if needed and schedules the daily local notification
  /// at [hour]:[minute] local time (default 20:00 / 8:00 PM).
  Future<ReminderEnableStatus> enableAndScheduleDailyReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    final ready = await init();
    if (!ready) return ReminderEnableStatus.unsupported;

    final granted = await requestPermission();
    if (!granted) return ReminderEnableStatus.permissionDenied;

    return _scheduleInternal(
      hour: hour,
      minute: minute,
      title: title,
      body: body,
    );
  }

  /// Reschedules an already-enabled reminder (e.g. when user changes time or language)
  /// without re-prompting if permission is already active.
  Future<ReminderEnableStatus> rescheduleExistingReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    final ready = await init();
    if (!ready) return ReminderEnableStatus.unsupported;

    return _scheduleInternal(
      hour: hour,
      minute: minute,
      title: title,
      body: body,
    );
  }

  Future<ReminderEnableStatus> _scheduleInternal({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'gita_daily_shlok_channel',
        'Daily Shlok Reminder',
        channelDescription: 'Gentle daily reminder to read one Bhagavad Gita shlok',
        icon: 'ic_stat_gita',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    final scheduled = _nextInstanceOfLocalTime(hour, minute);

    try {
      await _plugin.cancel(_dailyNotificationId);
      await _plugin.zonedSchedule(
        _dailyNotificationId,
        title,
        body,
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      return ReminderEnableStatus.scheduled;
    } catch (e) {
      debugPrint('ReminderService primary schedule fallback: $e');
      try {
        await _plugin.zonedSchedule(
          _dailyNotificationId,
          title,
          body,
          scheduled,
          details,
          androidScheduleMode: AndroidScheduleMode.inexact,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
        return ReminderEnableStatus.scheduled;
      } catch (inner) {
        debugPrint('ReminderService schedule error: $inner');
        return ReminderEnableStatus.unsupported;
      }
    }
  }

  Future<int> pendingCount() async {
    final ready = await init();
    if (!ready) return 0;
    try {
      final list = await _plugin.pendingNotificationRequests();
      return list.length;
    } catch (_) {
      return 0;
    }
  }

  Future<void> cancelDailyReminder() async {
    final ready = await init();
    if (!ready) return;
    try {
      await _plugin.cancel(_dailyNotificationId);
    } catch (e) {
      debugPrint('ReminderService cancel error: $e');
    }
  }
}
