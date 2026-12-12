import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/medication.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz_data.initializeTimeZones();

    // Tunisia is UTC+1. Change this location if you use the app in another
    // time zone. The rest of the app works without changing this value.
    tz.setLocalLocation(tz.getLocation('Africa/Tunis'));

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  int _notificationId(String medicationId, int index) {
    final value = '$medicationId-$index';
    return value.codeUnits.fold<int>(0, (sum, unit) => sum * 31 + unit) &
        0x7fffffff;
  }

  Future<void> refresh(List<Medication> medications) async {
    await _plugin.cancelAll();

    for (final medication in medications.where((item) => item.active)) {
      for (var i = 0; i < medication.times.length; i++) {
        final parts = medication.times[i].split(':');
        if (parts.length != 2) continue;
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour == null || minute == null) continue;

        final now = tz.TZDateTime.now(tz.local);
        var scheduled = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          hour,
          minute,
        );
        if (!scheduled.isAfter(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }

        await _plugin.zonedSchedule(
          _notificationId(medication.id, i),
          'Time for ${medication.name}',
          'Take ${medication.dose}. ${medication.instructions}',
          scheduled,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'medicine_reminders',
              'Medicine reminders',
              channelDescription: 'Daily reminders for your medicines',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    }
  }
}
