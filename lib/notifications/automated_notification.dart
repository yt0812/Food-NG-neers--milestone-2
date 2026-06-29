import 'package:flutter_local_notifications/flutter_local_notifications.dart'; //notification 
import 'dart:io';
import 'package:timezone/data/latest_all.dart' as tz; //time zone data for different countries
import 'package:timezone/timezone.dart' as tz;//timezone commands
//as tz so that no need to type out the full name 
import 'package:flutter_timezone/flutter_timezone.dart';

class AutomatedNotification {
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    final timezoneInfo = await FlutterTimezone.getLocalTimezone();
    final String timeZoneName = timezoneInfo.identifier;
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    //request permission to have notifications 
    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation = 
        _notificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      await androidImplementation?.requestNotificationsPermission();
      await androidImplementation?.requestExactAlarmsPermission();
    }
    
    const AndroidInitializationSettings androidSettings = 
        AndroidInitializationSettings('@mipmap/ic_launcher'); //when notification pops up, app logo appears also

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _notificationsPlugin.initialize(settings);
  }

  Future<void> scheduleMealReminder(int id, String title, String body, Duration timeInterval) async { 
    final DateTime nowUtc = DateTime.now().toUtc();
    final DateTime scheduledTime = nowUtc.add(const Duration(seconds: 10)).add(timeInterval); //10 seconds buffer
    final tz.TZDateTime tzScheduledDate = tz.TZDateTime.from(scheduledTime, tz.local);
  
    print("DEBUG: Current UTC: $nowUtc"); //testing if notifications is set correctly
    print("DEBUG: Scheduled for: $tzScheduledDate");

    await _notificationsPlugin.zonedSchedule(
      id, // 0=reminder to upload breakfast within an hour, 1=reminder that lunch can be uploaded, 11= reminder to upload lunch within an hour, 2=reminder that dinner can be uploaded, 22=reminder to upload dinner within an hour
      title, 
      body, 
      tzScheduledDate, 
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_meal_reminders_v11',
          'Meal Reminders',
          channelDescription: 'Daily meal tracking reminders',
          importance: Importance.max,
          priority: Priority.high,
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, //notification will be delivered even if phone is in deep sleep state
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime, //notification will be delivered at the specific time
    );
  }

  Future<void> cancelReminder(int id) async {
    await _notificationsPlugin.cancel(id); //if user has already logged a meal for e.g. lunch, then the reminder to upload lunch would be cancelled
  }
}