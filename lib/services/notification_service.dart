import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../models/medicine.dart';
import '../models/patient.dart';
import '../utils/localization.dart';
import 'tts_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // 1. Initialize Timezone
    tz.initializeTimeZones();
    final tzInfo = await FlutterTimezone.getLocalTimezone();
    final String timeZoneName = tzInfo.identifier;
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    // 2. Initialize Notifications
    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();
    
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  // Handle tap on notification
  void _onNotificationTapped(NotificationResponse response) async {
    final String? payload = response.payload;
    if (payload != null) {
      // Payload format: "langCode|message"
      final parts = payload.split('|');
      if (parts.length == 2) {
        final langCode = parts[0];
        final message = parts[1];
        await TtsService().speak(message, langCode);
      }
    }
  }

  Future<List<int>> scheduleMedicineReminders(Patient patient, Medicine medicine) async {
    final List<int> scheduledIds = [];
    
    final prefs = await SharedPreferences.getInstance();
    final langCode = prefs.getString('language_code') ?? 'hi';
    final locale = AppLocalization(langCode);

    final String ttsMessage = locale.translate('medicine_reminder_body', arguments: {
      'patient': patient.name,
      'medicine': medicine.name,
    });

    final String backupMessage = locale.translate('backup_reminder_body', arguments: {
      'patient': patient.name,
      'medicine': medicine.name,
    });

    final String title = locale.translate('medicine_time');

    // Frequency: Daily at each specified time
    for (int i = 0; i < medicine.times.length; i++) {
      final timeStr = medicine.times[i]; // "HH:mm"
      final parts = timeStr.split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      final now = DateTime.now();
      DateTime startDate = medicine.startDate.isBefore(now) ? now : medicine.startDate;
      
      int daysToSchedule = medicine.endDate.difference(startDate).inDays + 1;
      if (daysToSchedule > 30) daysToSchedule = 30; // 30 day safety limit
      if (daysToSchedule < 1) daysToSchedule = 1;

      for (int day = 0; day < daysToSchedule; day++) {
        final scheduleDate = startDate.add(Duration(days: day));
        final tzDate = tz.TZDateTime(
          tz.local,
          scheduleDate.year,
          scheduleDate.month,
          scheduleDate.day,
          hour,
          minute,
        );

        if (tzDate.isBefore(tz.TZDateTime.now(tz.local))) continue;

        // --- 1. Main Notification ---
        final mainId = medicine.notificationBaseId + (i * 1000) + day;
        scheduledIds.add(mainId);

        await _notificationsPlugin.zonedSchedule(
          mainId,
          title,
          ttsMessage,
          tzDate,
          _getNotificationDetails(timeStr, ttsMessage),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          payload: "$langCode|$ttsMessage",
        );

        // --- 2. Backup Notification (+5 mins) ---
        final backupId = mainId + 50000; // Safe offset
        scheduledIds.add(backupId);
        final backupTzDate = tzDate.add(const Duration(minutes: 5));

        await _notificationsPlugin.zonedSchedule(
          backupId,
          "$title (BACKUP)",
          backupMessage,
          backupTzDate,
          _getNotificationDetails(timeStr, backupMessage),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          payload: "$langCode|$backupMessage",
        );
      }
    }
    return scheduledIds;
  }

  NotificationDetails _getNotificationDetails(String timeStr, String message) {
    final groupKey = "com.maati.neha.meds.$timeStr";
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'medicine_reminders',
        'Medicine Reminders',
        channelDescription: 'Notifications for medicine intake',
        importance: Importance.max,
        priority: Priority.high,
        groupKey: groupKey,
        styleInformation: BigTextStyleInformation(message),
      ),
      iOS: DarwinNotificationDetails(
        threadIdentifier: groupKey,
      ),
    );
  }

  Future<void> cancelSpecificReminders(List<int> ids) async {
    for (final id in ids) {
      await _notificationsPlugin.cancel(id);
    }
  }
}
