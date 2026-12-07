import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';
import 'package:guildwars2_companion/features/event/services/notification.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;
import 'package:timezone/timezone.dart' as tz;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  ffi.sqfliteFfiInit();
  sqflite.databaseFactory = ffi.databaseFactoryFfi;

  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  const timezoneChannel = MethodChannel('flutter_timezone');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory directory;
  late NotificationService service;
  late List<MethodCall> calls;
  late bool failScheduling;
  late bool allowNotifications;
  late bool allowExactAlarms;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp(
      'gw2_notifications_test_',
    );
    await sqflite.databaseFactory.setDatabasesPath(directory.path);
    calls = [];
    failScheduling = false;
    allowNotifications = true;
    allowExactAlarms = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(
      timezoneChannel,
      (call) async => 'America/New_York',
    );
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (failScheduling && call.method == 'zonedSchedule') {
        throw PlatformException(code: 'schedule_failed');
      }
      if (call.method == 'initialize') return true;
      if (call.method == 'requestNotificationsPermission')
        return allowNotifications;
      if (call.method == 'requestExactAlarmsPermission')
        return allowExactAlarms;
      return null;
    });
    final plugin = FlutterLocalNotificationsPlugin();
    service = NotificationService(plugin: plugin);
    await service.initializeNotifications();
  });

  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(timezoneChannel, null);
    debugDefaultTargetPlatformOverride = null;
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

    final args = calls
        .singleWhere((call) => call.method == 'zonedSchedule')
        .arguments;
    expect(args['id'], item.id);
    expect(
      DateTime.parse(args['scheduledDateTimeISO8601']).millisecondsSinceEpoch,
      item.dateTime.millisecondsSinceEpoch,
    );
    expect(args['timeZoneName'], 'America/New_York');
    expect(args['matchDateTimeComponents'], isNull);
    expect(args['title'], 'Test boss');
    expect(args['body'], 'Spawning in 10 minutes');
    expect(args['platformSpecifics']['channelId'], 'event_notifications');
    expect(service.getScheduledNotifications().single.id, item.id);
  });

  test('schedules and removes a daily notification', () async {
    final item = notification(NotificationType.DAILY);
    await service.scheduleNotification(item);

    final args = calls
        .singleWhere((call) => call.method == 'zonedSchedule')
        .arguments;
    expect(args['id'], item.id);
    final scheduled = tz.TZDateTime.from(
      item.dateTime,
      tz.getLocation('America/New_York'),
    );
    expect(
      args['scheduledDateTime'],
      startsWith(
        '${scheduled.year}-${scheduled.month.toString().padLeft(2, '0')}-${scheduled.day.toString().padLeft(2, '0')}T${scheduled.hour.toString().padLeft(2, '0')}:${scheduled.minute.toString().padLeft(2, '0')}',
      ),
    );
    expect(args['matchDateTimeComponents'], DateTimeComponents.time.index);
    expect(service.getScheduledNotifications().single.id, item.id);

    await service.removeScheduledNotification(item.id);
    expect(
      calls.singleWhere((call) => call.method == 'cancel').arguments['id'],
      item.id,
    );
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

  test('cancels the native notification if persistence fails', () async {
    final blockingFile = File(path.join(directory.path, 'not-a-directory'));
    await blockingFile.writeAsString('occupied');
    await sqflite.databaseFactory.setDatabasesPath(blockingFile.path);
    final item = notification(NotificationType.SINGLE);
    try {
      await expectLater(
        service.scheduleNotification(item),
        throwsA(isA<Exception>()),
      );
      expect(
        calls.singleWhere((call) => call.method == 'cancel').arguments['id'],
        item.id,
      );
      expect(service.getScheduledNotifications(), isEmpty);
    } finally {
      await sqflite.databaseFactory.setDatabasesPath(directory.path);
      await blockingFile.delete();
    }
  });

  test(
    'notifications scheduled in the same second keep distinct IDs',
    () async {
      final first = notification(NotificationType.DAILY);
      await service.scheduleNotification(first);
      final second = notification(NotificationType.DAILY);
      await service.scheduleNotification(second);
      expect(second.id, isNot(first.id));
      expect(
        service.getScheduledNotifications().map((n) => n.id),
        containsAll([first.id, second.id]),
      );
    },
  );

  test('denied permissions do not schedule or persist', () async {
    allowNotifications = false;
    await expectLater(
      service.scheduleNotification(notification(NotificationType.SINGLE)),
      throwsStateError,
    );
    expect(calls.where((call) => call.method == 'zonedSchedule'), isEmpty);
    expect(service.getScheduledNotifications(), isEmpty);

    allowNotifications = true;
    allowExactAlarms = false;
    await expectLater(
      service.scheduleNotification(notification(NotificationType.DAILY)),
      throwsStateError,
    );
    expect(calls.where((call) => call.method == 'zonedSchedule'), isEmpty);
    expect(service.getScheduledNotifications(), isEmpty);
  });

  test(
    'existing daily schedules are read without changing their IDs',
    () async {
      final db = await sqflite.openDatabase(
        path.join(directory.path, 'notifications.db'),
      );
      final time = DateTime.now().add(const Duration(days: 1));
      await db.insert('notifications', {
        'id': 42,
        'type': NotificationType.DAILY.index,
        'event_id': 'example',
        'event_name': 'Test boss',
        'date_time': time.millisecondsSinceEpoch ~/ 60000,
        'spawn_date_time': time.millisecondsSinceEpoch ~/ 60000,
        'offset': 10,
      });
      await db.close();
      final reloaded = NotificationService(
        plugin: FlutterLocalNotificationsPlugin(),
      );
      await reloaded.initializeNotifications();
      expect(reloaded.getScheduledNotifications().single.id, 42);
      expect(calls.where((call) => call.method == 'zonedSchedule'), isEmpty);
      await reloaded.removeScheduledNotification(42);
      expect(
        calls.singleWhere((call) => call.method == 'cancel').arguments['id'],
        42,
      );
    },
  );
}
