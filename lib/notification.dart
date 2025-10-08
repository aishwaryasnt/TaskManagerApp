
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Mobile-only imports
import 'dart:io' show Platform;
import 'package:android_intent_plus/android_intent.dart';
import 'package:package_info_plus/package_info_plus.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // Singleton pattern
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> initialize() async {
    if (kIsWeb) {
      // Web notifications are limited; just log initialization
      print("Web notifications initialized (limited functionality).");
      return;
    }

    // Mobile initialization
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/task');
    const iosSettings = DarwinInitializationSettings();

    final settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(settings);

    // Create Android notification channel
    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'task_channel',
        'Task Reminders',
        description: 'Notification for task reminders',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound('alarm'),
      );

      final androidPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(channel);
    }

    // Request permission on iOS/macOS
    if (Platform.isIOS || Platform.isMacOS) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    print("Mobile notifications initialized ✅");
  }

  /// Show scheduled notification (Mobile) or delayed notification (Web)
  Future<void> showScheduledNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDateTime,
  }) async {
    if (kIsWeb) {
      // Web: show notification after delay (page must be open)
      final duration = scheduledDateTime.difference(DateTime.now());
      if (duration.isNegative) return;

      Future.delayed(duration, () {
        print("Web Notification: $title - $body");
      });
      return;
    }

    final location = tz.getLocation('Asia/Kolkata');
    final scheduledTZDateTime = tz.TZDateTime.from(scheduledDateTime, location);

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTZDateTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'task_channel',
          'Task Reminders',
          channelDescription: 'Notification for task reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
      UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  /// Open notification settings (Mobile only)
  Future<void> openNotificationSettings() async {
    if (kIsWeb) return;

    if (Platform.isAndroid) {
      final packageInfo = await PackageInfo.fromPlatform();
      final intent = AndroidIntent(
        action: 'android.settings.APP_NOTIFICATION_SETTINGS',
        arguments: <String, dynamic>{
          'android.provider.extra.APP_PACKAGE': packageInfo.packageName,
        },
      );
      await intent.launch();
    }
  }

  /// Print package name (Mobile only)
  Future<void> printPackageName() async {
    if (kIsWeb) return;

    final packageInfo = await PackageInfo.fromPlatform();
    print("Package Name: ${packageInfo.packageName}");
  }
}

