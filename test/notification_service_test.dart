import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';
import 'package:guildwars2_companion/features/event/services/notification.dart';
import 'package:path/path.dart' as path;
import 'package:platform/testing.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ffi.sqfliteFfiInit();
  sqflite.databaseFactory = ffi.databaseFactoryFfi;

  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  Directory directory;
  NotificationService service;
  List<MethodCall> calls;
  bool failScheduling;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('gw2_notifications_test_');
    await sqflite.databaseFactory.setDatabasesPath(directory.path);
    calls = [];
    failScheduling = false;
    channel.setMockMethodCallHandler((call) async {
      calls.add(call);
      if (failScheduling && call.method == 'schedule') {
        throw PlatformException(code: 'schedule_failed');
      }
      if (call.method == 'initialize') return true;
      return null;
    });
    final plugin = FlutterLocalNotificationsPlugin.private(
        TestPlatform.native(operatingSystem: 'android'));
    service = NotificationService(plugin: plugin);
    await service.initializeNotifications();
  });

  tearDown(() async {
    channel.setMockMethodCallHandler(null);
    await sqflite.deleteDatabase(path.join(directory.path, 'notifications.db'));
    await directory.delete();
  });

  ScheduledNotification notification(NotificationType type) {
    return ScheduledNotification(
      type: type,
      eventId: 'example',
      eventName: 'Test boss',
      eventType: EventType.WORLD_BOSS,
      spawnDateTime: DateTime.now().add(const Duration(days: 1)),
      offset: const Duration(minutes: 10),
    );
  }

  test('schedules and persists a single notification', () async {
    final item = notification(NotificationType.SINGLE);
    await service.scheduleNotification(item);

    final args = calls.singleWhere((call) => call.method == 'schedule').arguments;
    expect(args['id'], item.id);
    expect(args['millisecondsSinceEpoch'], item.dateTime.millisecondsSinceEpoch);
    expect(args['title'], 'Test boss');
    expect(args['body'], 'Spawning in 10 minutes');
    expect(args['platformSpecifics']['channelId'], 'event_notifications');
    expect(service.getScheduledNotifications().single.id, item.id);
  });

  test('schedules and removes a daily notification', () async {
    final item = notification(NotificationType.DAILY);
    await service.scheduleNotification(item);

    final args =
        calls.singleWhere((call) => call.method == 'showDailyAtTime').arguments;
    expect(args['id'], item.id);
    expect(args['repeatTime']['hour'], item.dateTime.hour);
    expect(args['repeatTime']['minute'], item.dateTime.minute);
    expect(service.getScheduledNotifications().single.id, item.id);

    await service.removeScheduledNotification(item.id);
    expect(
        calls.singleWhere((call) => call.method == 'cancel').arguments['id'],
        item.id);
    expect(service.getScheduledNotifications(), isEmpty);
  });

  test('does not save a notification when scheduling fails', () async {
    failScheduling = true;
    await expectLater(
      service.scheduleNotification(notification(NotificationType.SINGLE)),
      throwsA(isA<PlatformException>()),
    );
    expect(service.getScheduledNotifications(), isEmpty);
  });
}
