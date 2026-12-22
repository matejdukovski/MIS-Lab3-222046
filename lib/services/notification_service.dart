import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Reminds the user to open the application and see the random recipe
/// of the day. The daily reminder is a local notification, and Firebase
/// Cloud Messaging is used for the push notifications.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  // The time of the daily reminder.
  static const int reminderHour = 12;
  static const int reminderMinute = 0;

  static const String topic = 'daily_recipe';
  static const int _dailyReminderId = 0;
  static const int _pushId = 1;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_recipe',
      'Рецепт на денот',
      channelDescription: 'Дневен потсетник за рандом рецептот на денот',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  DateTime? _lastOpened;

  /// [onOpened] is called when the user taps on a notification.
  Future<void> init({required VoidCallback onOpened}) async {
    void openOnce() => _openOnce(onOpened);

    await _initLocal(openOnce);
    await _scheduleDailyReminder();
    if (Firebase.apps.isNotEmpty) {
      await _initPush(openOnce);
    }
  }

  // When Android has closed the application in the background, one tap can
  // be reported twice: as the launch notification and as a new response.
  void _openOnce(VoidCallback onOpened) {
    final now = DateTime.now();
    final last = _lastOpened;
    if (last != null && now.difference(last) < const Duration(seconds: 3)) {
      return;
    }
    _lastOpened = now;
    onOpened();
  }

  Future<void> _initLocal(VoidCallback onOpened) async {
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (_) => onOpened(),
    );

    // The application was closed and it was opened from the reminder.
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      onOpened();
    }

    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> _scheduleDailyReminder() async {
    tz_data.initializeTimeZones();
    final timezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezone.identifier));

    await _local.zonedSchedule(
      id: _dailyReminderId,
      title: 'Рецепт на денот',
      body: 'Отворете ја апликацијата и видете го рандом рецептот на денот!',
      scheduledDate: nextReminder(tz.TZDateTime.now(tz.local)),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // Repeat every day at the same time.
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// The first reminder time after [now].
  @visibleForTesting
  static tz.TZDateTime nextReminder(tz.TZDateTime now) {
    final today = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      reminderHour,
      reminderMinute,
    );
    if (today.isAfter(now)) return today;
    return tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day + 1,
      reminderHour,
      reminderMinute,
    );
  }

  Future<void> _initPush(VoidCallback onOpened) async {
    final messaging = FirebaseMessaging.instance;

    // While the application is open, Android does not show the
    // push notifications, so they are shown as local ones.
    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      if (notification == null) return;
      _local.show(
        id: _pushId,
        title: notification.title,
        body: notification.body,
        notificationDetails: _details,
      );
    });

    FirebaseMessaging.onMessageOpenedApp.listen((_) => onOpened());
    if (await messaging.getInitialMessage() != null) {
      onOpened();
    }

    try {
      // The token is used for sending a test message from the console.
      // ignore: deprecated_member_use
      debugPrint('FCM token: ${await messaging.getToken()}');
      await messaging.subscribeToTopic(topic);
    } catch (e) {
      debugPrint('Firebase Messaging is not available: $e');
    }
  }
}
