import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Initialize timezone data
    tz.initializeTimeZones();
    
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _notifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<void> showRecipeFavoriteNotification(String recipeName) async {
    const androidDetails = AndroidNotificationDetails(
      'recipe_favorites',
      'Recipe Favorites',
      channelDescription: 'Notifications for recipe favorites',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFFFF7043),
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '❤️ Recipe Added to Favorites!',
      '$recipeName has been saved to your favorites',
      notificationDetails,
      payload: 'favorite_$recipeName',
    );

    HapticFeedback.lightImpact();
  }

  Future<void> showCookingReminderNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'cooking_reminders',
      'Cooking Reminders',
      channelDescription: 'Reminders to try new recipes',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFFFF7043),
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final messages = [
      "🍲 It's dinner time! Try a new recipe",
      "👨‍🍳 Ready to cook something delicious?",
      "🥘 Explore new flavors today!",
      "🍽️ Time to create culinary magic!",
      "🔥 Your kitchen is calling!",
    ];

    final message = messages[DateTime.now().millisecond % messages.length];

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      'FlavorVerse',
      message,
      notificationDetails,
      payload: 'cooking_reminder',
    );
  }

  Future<void> showRecipeSharedNotification(String recipeName) async {
    const androidDetails = AndroidNotificationDetails(
      'recipe_sharing',
      'Recipe Sharing',
      channelDescription: 'Notifications for recipe sharing',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF4DD0E1),
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '📤 Recipe Shared!',
      'You shared "$recipeName" successfully',
      notificationDetails,
      payload: 'shared_$recipeName',
    );

    HapticFeedback.selectionClick();
  }

  Future<void> showCookingTimerNotification(String recipeName, String step) async {
    const androidDetails = AndroidNotificationDetails(
      'cooking_timer',
      'Cooking Timer',
      channelDescription: 'Timer notifications during cooking',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFFFFAB40),
      playSound: true,
      enableVibration: true,
      ongoing: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '⏰ Cooking Timer',
      '$recipeName - $step',
      notificationDetails,
      payload: 'timer_$recipeName',
    );

    HapticFeedback.mediumImpact();
  }

  Future<void> showCookingCompleteNotification(String recipeName) async {
    const androidDetails = AndroidNotificationDetails(
      'cooking_complete',
      'Cooking Complete',
      channelDescription: 'Notifications when cooking is complete',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: Color(0xFF4CAF50),
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch.remainder(100000),
      '🎉 Cooking Complete!',
      'Congratulations! Your $recipeName is ready to serve',
      notificationDetails,
      payload: 'complete_$recipeName',
    );

    HapticFeedback.heavyImpact();
  }

  Future<void> scheduleDailyReminder() async {
    await _notifications.zonedSchedule(
      0,
      'FlavorVerse',
      '🍽️ Discover new recipes today!',
      _nextInstanceOfTime(18, 0), // 6 PM
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminders',
          'Daily Reminders',
          channelDescription: 'Daily cooking reminders',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
          color: Color(0xFFFF7043),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'daily_reminder',
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);
    
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    return tz.TZDateTime.from(scheduledDate, tz.UTC);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }
}

