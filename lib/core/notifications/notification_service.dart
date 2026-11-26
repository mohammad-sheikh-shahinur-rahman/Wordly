import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Offline-first daily practice reminders. `scheduleDailyReminder()` anchors
/// a repeating local notification at 8 pm local time; the toggle state is
/// persisted so the next app start can re-anchor the schedule (OS may reset
/// alarms after reboot). No server required.
class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static const int _reminderId = 1001;
  static const String _enabledKey = 'dailyReminder.enabled';
  bool _isInitialized = false;
  String? _zoneName;

  NotificationService._internal();

  bool get _isReady => _isInitialized && _zoneName != null;

  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;
    try {
      const initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
      );
      await _notificationsPlugin.initialize(settings: initializationSettings);
      tzdata.initializeTimeZones();
      try {
        final zone = await FlutterTimezone.getLocalTimezone();
        _zoneName = zone.identifier;
        tz.setLocalLocation(tz.getLocation(_zoneName!));
      } catch (_) {
        // Rare devices expose an unmapped zone name — leave tz default (UTC);
        // scheduling stays functional with a shifted target hour.
      }
    } catch (e) {
      // Notification plugin initialization graceful fallback
      _isInitialized = false;
    }
  }

  Future<bool> get isReminderEnabled async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_enabledKey) ?? false;
  }

  /// Profile toggle entry point: persists the choice, handles the Android 13+
  /// runtime permission and schedules/cancels the daily slot accordingly.
  Future<void> setDailyReminderEnabled(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, enabled);
    if (!enabled) {
      await cancelDailyReminder();
      return;
    }
    try {
      final android = _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        await android.requestNotificationsPermission();
      }
    } catch (_) {}
    await scheduleDailyReminder();
  }

  Future<void> scheduleDailyReminder() async {
    if (!_isInitialized) await init();
    if (!_isReady) {
      // Still persist the toggle — scheduling becomes a graceful no-op here
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, true);
    if (!_isReady) return;
    const androidDetails = AndroidNotificationDetails(
      'wordly_daily_channel',
      'Daily Learning Reminders',
      channelDescription:
          'Notifications to remind you to complete daily English vocabulary & lessons',
      importance: Importance.high,
      priority: Priority.high,
    );
    const notificationDetails = NotificationDetails(android: androidDetails);
    try {
      final local = tz.getLocation(_zoneName!);
      final now = tz.TZDateTime.now(local);
      var when = tz.TZDateTime(local, now.year, now.month, now.day, 20);
      if (!when.isAfter(now)) {
        when = when.add(const Duration(days: 1));
      }
      await _notificationsPlugin.zonedSchedule(
        id: _reminderId,
        title: 'Wordly Daily Reminder 📚',
        body: 'Keep your streak alive! 15 minutes of practice today will build your confidence.',
        notificationDetails: notificationDetails,
        scheduledDate: when,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      // Ignore if notification permissions denied
    }
  }

  Future<void> cancelDailyReminder() async {
    try {
      await _notificationsPlugin.cancel(id: _reminderId);
    } catch (_) {}
  }

  /// Called on app start: if the toggle is on, re-anchor the next 8 pm slot.
  Future<void> refreshIfEnabled() async {
    if (await isReminderEnabled) {
      await scheduleDailyReminder();
    }
  }
}
