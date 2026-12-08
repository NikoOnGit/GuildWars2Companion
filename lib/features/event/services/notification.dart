import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:guildwars2_companion/features/event/database_configurations/notification.dart';
import 'package:guildwars2_companion/features/event/models/notification.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:guildwars2_companion/core/services/database_migration.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;
  final DateTime Function() _now;
  late final NotificationDetails _defaultNotificationDetails;

  List<ScheduledNotification> _scheduledNotifications = [];

  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    DateTime Function()? now,
  }) : _flutterLocalNotificationsPlugin =
           plugin ?? FlutterLocalNotificationsPlugin(),
       _now = now ?? DateTime.now;

  Future<void> initializeNotifications() async {
    final initialized = await _flutterLocalNotificationsPlugin.initialize(
      settings: InitializationSettings(
        android: AndroidInitializationSettings("ic_notification"),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    if (initialized == false) {
      throw StateError('Notification initialization failed.');
    }

    tz_data.initializeTimeZones();

    _defaultNotificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'event_notifications',
        'World bosses and Meta events',
        channelDescription:
            'Notifications for upcoming World bosses and Meta events',
        largeIcon: DrawableResourceAndroidBitmap("ic_notification_large"),
        color: Colors.red,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: false,
        presentSound: true,
      ),
    );

    await _loadNotifications();
  }

  List<ScheduledNotification> getScheduledNotifications() =>
      _scheduledNotifications;

  Future<void> scheduleNotification(ScheduledNotification notification) async {
    if (notification.eventType == null) {
      throw StateError(
        'Cannot schedule a stored notification without its event type.',
      );
    }
    final now = _now().toUtc();
    notification.dateTime = notification.spawnDateTime.subtract(
      notification.offset,
    );
    if (notification.type == NotificationType.DAILY) {
      final utcTime = notification.dateTime.toUtc();
      var next = DateTime.utc(
        now.year,
        now.month,
        now.day,
        utcTime.hour,
        utcTime.minute,
        utcTime.second,
        utcTime.millisecond,
        utcTime.microsecond,
      );
      if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
      notification.dateTime = next;
      notification.spawnDateTime = next.add(notification.offset);
    } else if (!notification.dateTime.isAfter(now)) {
      throw StateError('The notification time must be in the future.');
    }
    await _requestPermissions();

    notification.id = _getUniqueId();
    notification.eventName =
        notification.eventName +
        (notification.eventType == EventType.META_EVENT ? " event" : "");

    String description = "";

    if (notification.eventType == EventType.META_EVENT)
      description += "Starting ";
    else
      description += "Spawning ";

    if (notification.offset.inMinutes == 0)
      description += "now";
    else if (notification.offset.inMinutes >= 60)
      description += "in ${notification.offset.inHours} hours";
    else
      description += "in ${notification.offset.inMinutes} minutes";

    await _flutterLocalNotificationsPlugin.zonedSchedule(
      id: notification.id,
      title: notification.eventName,
      body: description,
      // Game schedules repeat in UTC, not at a fixed local time across DST.
      scheduledDate: tz.TZDateTime.from(notification.dateTime, tz.UTC),
      notificationDetails: _defaultNotificationDetails,
      androidScheduleMode: AndroidScheduleMode.exact,
      matchDateTimeComponents: notification.type == NotificationType.DAILY
          ? DateTimeComponents.time
          : null,
    );

    Database? database;
    try {
      database = await _getDatabase();
      await database.insert(
        "notifications",
        notification.toDb(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (error, stackTrace) {
      try {
        await _flutterLocalNotificationsPlugin.cancel(id: notification.id);
      } catch (cancelError) {
        throw StateError(
          'Saving notification failed ($error), and cancelling it also failed ($cancelError).',
        );
      } finally {
        if (database != null) await database.close();
      }
      Error.throwWithStackTrace(error, stackTrace);
    }

    await _loadNotifications(useConnection: database);
  }

  Future<void> removeScheduledNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id: id);

    Database database = await _getDatabase();

    await database.delete('notifications', where: "id = ?", whereArgs: [id]);

    await _loadNotifications(useConnection: database);
  }

  Future<bool> removeExpiredNotifications() async {
    if (_scheduledNotifications.any(
      (n) =>
          n.type == NotificationType.SINGLE &&
          n.dateTime.millisecondsSinceEpoch ~/ 60000 <
              _now().millisecondsSinceEpoch ~/ 60000,
    )) {
      await _loadNotifications();

      return true;
    }

    return false;
  }

  Future<Database> _getDatabase() async {
    return await openDatabaseWithMigration(
      join(await getDatabasesPath(), 'notifications.db'),
      NotificationConfiguration.config,
    );
  }

  Future<void> _loadNotifications({Database? useConnection}) async {
    Database notificationDatabase = useConnection ?? await _getDatabase();

    try {
      await notificationDatabase.delete(
        'notifications',
        // Stored times have minute precision; keep the current minute.
        where: "date_time < ? and type = ?",
        whereArgs: [
          _now().millisecondsSinceEpoch ~/ 60000,
          NotificationType.SINGLE.index,
        ],
      );

      final List<Map<String, dynamic>> notifications =
          await notificationDatabase.query('notifications');
      _scheduledNotifications = List.generate(
        notifications.length,
        (i) => ScheduledNotification.fromDb(notifications[i]),
      );
    } finally {
      await notificationDatabase.close();
    }
  }

  Future<void> _requestPermissions() async {
    final iosGranted = await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    if (iosGranted == false) {
      throw StateError('Notification permission was denied.');
    }
    final android = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      if (await android.requestNotificationsPermission() == false) {
        throw StateError('Notification permission was denied.');
      }
      if (await android.requestExactAlarmsPermission() == false) {
        throw StateError('Exact alarm permission was denied.');
      }
    }
  }

  int _getUniqueId() {
    var id = _now().millisecondsSinceEpoch ~/ 1000;
    final existingIds = _scheduledNotifications.map((n) => n.id).toSet();
    while (existingIds.contains(id)) {
      id++;
    }
    if (id > 0x7fffffff) {
      throw StateError('No valid notification ID is available.');
    }
    return id;
  }
}
