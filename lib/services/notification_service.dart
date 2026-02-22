import 'dart:io';
import 'package:flutter/foundation.dart'; // Required for kIsWeb
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  // Singleton pattern
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Initialize Timezone Database
    tz.initializeTimeZones();

    // 2. Android Initialization Settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // 3. Apple (iOS and macOS) Initialization Settings
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    // 4. Combined Initialization Settings
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    // 5. Initialize the plugin (Safe check for Web)
    if (kIsWeb) {
      print("Web: Notification plugin initialization skipped.");
    } else {
      await flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) async {
          // Handle logic when user taps the notification
        },
      );
    }

    // 6. Request Android 13+ Permissions explicitly
    if (!kIsWeb && Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }
  }

  // ==================================================
  // SCHEDULE DAILY NOTIFICATION
  // ==================================================
  Future<void> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    // Don't run notification logic on Web to prevent crashes
    if (kIsWeb) {
      print("Web: Simulated notification for $title at $hour:$minute");
      return;
    }

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_medicine_channel',
          'Medicine Reminders',
          channelDescription: 'Reminders to take medicine daily',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(
          presentSound: true,
        ),
        macOS: DarwinNotificationDetails(
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ==================================================
  // HELPER: CALCULATE NEXT INSTANCE OF TIME
  // ==================================================
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  // ==================================================
  // CANCEL INDIVIDUAL NOTIFICATION
  // ==================================================
  Future<void> cancelNotification(int id) async {
    if (kIsWeb) {
      print("Web: Skipping individual cancel");
      return;
    }
    try {
      await flutterLocalNotificationsPlugin.cancel(id);
    } catch (e) {
      print("Notification Error: $e");
    }
  }

  // ==================================================
  // CANCEL ALL NOTIFICATIONS
  // ==================================================
  Future<void> cancelAll() async {
    // Prevent crash on Chrome
    if (kIsWeb) {
      print("Web: Skipping cancel all");
      return;
    }
    
    try {
      await flutterLocalNotificationsPlugin.cancelAll();
    } catch (e) {
      print("Notification Error: $e");
    }
  }
}