import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:myapp/services/audio_service.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
void onDidReceiveNotificationResponse(NotificationResponse notificationResponse) {
  if (notificationResponse.payload != null && notificationResponse.payload!.isNotEmpty) {
    debugPrint("Notification payload: ${notificationResponse.payload}");
    AudioService().playRingtone(notificationResponse.payload!);
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // HIGH PRIORITY: Acts like an alarm clock, wakes screen, makes sound.
  final AndroidNotificationDetails highPriorityDetails = const AndroidNotificationDetails(
    'high_priority_channel',
    'Alarm Notifications',
    channelDescription: 'Rings like an alarm clock',
    importance: Importance.max,
    priority: Priority.high,
    fullScreenIntent: true,
    category: AndroidNotificationCategory.alarm,
  );

  // LOW PRIORITY: Quiet bar notification, no interruption.
  final AndroidNotificationDetails lowPriorityDetails = const AndroidNotificationDetails(
    'low_priority_channel',
    'Standard Notifications',
    channelDescription: 'Shows in the notification bar only',
    importance: Importance.low,
    priority: Priority.low,
  );

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings();

    const InitializationSettings settings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: onDidReceiveNotificationResponse,
    );

  }

  Future<void> requestNotificationsPermission() async {
     if (defaultTargetPlatform == TargetPlatform.iOS) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions();
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidImplementation?.requestNotificationsPermission();
      await androidImplementation?.requestExactAlarmsPermission();
    }
  }
  
  Future<void> show({required int id, required String title, required String body}) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test Notifications',
      channelDescription: 'Channel for test notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails notificationDetails = NotificationDetails(android: androidDetails);

    await flutterLocalNotificationsPlugin.show(id: id, title: title, body: body, notificationDetails: notificationDetails);
  }

  Future<void> zonedSchedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required String priority,
    String? customRingtonePath,
  }) async {
    
    // Choose details based on priority
    final details = priority == 'High' 
        ? highPriorityDetails
        : lowPriorityDetails;
    
    // Choose schedule mode based on priority to bypass battery optimization for High
    final scheduleMode = priority == 'High' 
        ? AndroidScheduleMode.alarmClock 
        : AndroidScheduleMode.exactAllowWhileIdle;

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: NotificationDetails(android: details),
      androidScheduleMode: scheduleMode,
      payload: customRingtonePath,
    );
  }

  Future<void> scheduleWeeklyNotification({
    required int id,
    required String title,
    required String body,
    required int day, // 1 for Monday, 7 for Sunday
    required int hour,
    required int minute,
    required String priority,
    String? customRingtonePath,
  }) async {
    final tz.TZDateTime scheduledDate = _nextInstanceOfDayTime(day, hour, minute);

    await zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      priority: priority,
      customRingtonePath: customRingtonePath,
    );
  }

  tz.TZDateTime _nextInstanceOfDayTime(int day, int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    while (scheduledDate.weekday != day) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 7));
    }

    return scheduledDate;
  }

  Future<void> cancelNotification({required int id}) async {
    await flutterLocalNotificationsPlugin.cancel(id: id);
  }
}
