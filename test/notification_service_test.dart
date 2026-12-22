import 'package:flutter_test/flutter_test.dart';
import 'package:laboratory_3/services/notification_service.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  tz_data.initializeTimeZones();
  final skopje = tz.getLocation('Europe/Skopje');

  test('before noon the reminder is today', () {
    final next = NotificationService.nextReminder(
      tz.TZDateTime(skopje, 2026, 12, 31, 9),
    );
    expect(next, tz.TZDateTime(skopje, 2026, 12, 31, 12));
  });

  test('after noon the reminder is tomorrow', () {
    final next = NotificationService.nextReminder(
      tz.TZDateTime(skopje, 2026, 12, 31, 12),
    );
    expect(next, tz.TZDateTime(skopje, 2027, 1, 1, 12));
  });
}
