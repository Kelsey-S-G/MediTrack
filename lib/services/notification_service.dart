import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/medication_model.dart';
import '../models/appointment_model.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const String _medChannelId = 'medication_reminders';
  static const String _medChannelName = 'Medication Reminders';
  static const String _apptChannelId = 'appointment_alerts';
  static const String _apptChannelName = 'Appointment Alerts';

  // ---------------------------------------------------------------------------
  // Init
  // ---------------------------------------------------------------------------
  Future<void> init() async {
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Africa/Accra'));
    } catch (_) {}

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    // FIXED: Changed 'initializationSettings:' to 'settings:'
    await _notifications.initialize(
      settings: const InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      ),
      onDidReceiveNotificationResponse: (r) =>
          debugPrint('Notification tapped: ${r.payload}'),
    );

    await _createChannels();
  }


  Future<void> _createChannels() async {
    const medChannel = AndroidNotificationChannel(
      _medChannelId,
      _medChannelName,
      description: 'Reminders to take your medications on time',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );
    const apptChannel = AndroidNotificationChannel(
      _apptChannelId,
      _apptChannelName,
      description: 'Alerts for upcoming doctor appointments',
      importance: Importance.high,
      playSound: true,
    );
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(medChannel);
    await androidPlugin?.createNotificationChannel(apptChannel);
  }

  // ---------------------------------------------------------------------------
  // Permissions
  // ---------------------------------------------------------------------------
  Future<bool> requestPermissions() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    final iosPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    final androidGranted =
        await androidPlugin?.requestNotificationsPermission() ?? true;
    final iosGranted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        true;
    return androidGranted && iosGranted;
  }

  // ---------------------------------------------------------------------------
  // Immediate notification
  // ---------------------------------------------------------------------------
  Future<void> showMedicationReminder(
      String medicationName, String dosage) async {
    // v21: show() uses all named parameters
    await _notifications.show(
      id: medicationName.hashCode,
      title: '💊 Time for your medication',
      body: 'Take $dosage of $medicationName now',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _medChannelId,
          _medChannelName,
          icon: '@mipmap/ic_launcher',
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFF00478D),
          styleInformation: BigTextStyleInformation(
            "It's time to take $dosage of $medicationName. "
            'Stay on track with your medication schedule.',
            summaryText: 'MediTrack Medication Reminder',
          ),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: 'medication:$medicationName',
    );
  }

  // ---------------------------------------------------------------------------
  // Schedule recurring daily reminders for each dose
  // ---------------------------------------------------------------------------
  Future<void> scheduleMedicationReminders(Medication medication) async {
    await cancelMedicationReminders(medication.id);
    for (int i = 0; i < medication.scheduleTimes.length; i++) {
      final t = medication.scheduleTimes[i];
      await _scheduleDaily(
        id: '${medication.id}_$i'.hashCode,
        title: '💊 Medication Reminder',
        body: 'Time to take ${medication.dosage} of ${medication.name}',
        hour: t.hour,
        minute: t.minute,
        channelId: _medChannelId,
        channelName: _medChannelName,
        payload: 'medication:${medication.id}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Schedule appointment alerts (24h before and 1h before)
  // ---------------------------------------------------------------------------
  Future<void> scheduleAppointmentAlert(Appointment appointment) async {
    final minus24 = appointment.dateTime.subtract(const Duration(hours: 24));
    if (minus24.isAfter(DateTime.now())) {
      await _scheduleOnce(
        id: appointment.id.hashCode,
        title: '📅 Appointment Tomorrow',
        body: 'You have an appointment with ${appointment.doctorName} '
            'at ${appointment.doctorHospital}',
        scheduledDate: minus24,
        channelId: _apptChannelId,
        channelName: _apptChannelName,
        payload: 'appointment:${appointment.id}',
      );
    }
    final minus1 = appointment.dateTime.subtract(const Duration(hours: 1));
    if (minus1.isAfter(DateTime.now())) {
      await _scheduleOnce(
        id: '${appointment.id}_1h'.hashCode,
        title: '⏰ Appointment in 1 Hour',
        body: '${appointment.doctorName} at ${appointment.doctorHospital}',
        scheduledDate: minus1,
        channelId: _apptChannelId,
        channelName: _apptChannelName,
        payload: 'appointment:${appointment.id}',
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Internal helpers
  // ---------------------------------------------------------------------------
  Future<void> _scheduleDaily({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    required String channelId,
    required String channelName,
    String? payload,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    // v21: zonedSchedule() uses all named parameters
    // uiLocalNotificationDateInterpretation is REMOVED in v21
    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduled,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          icon: '@mipmap/ic_launcher',
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFF00478D),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  Future<void> _scheduleOnce({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String channelId,
    required String channelName,
    String? payload,
  }) async {
    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);

    // v21: all named parameters
    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tzDate,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          icon: '@mipmap/ic_launcher',
          importance: Importance.high,
          priority: Priority.high,
          color: const Color(0xFF00478D),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
    );
  }

  // ---------------------------------------------------------------------------
  // Cancel helpers
  // ---------------------------------------------------------------------------
  Future<void> cancelMedicationReminders(String medicationId) async {
    for (int i = 0; i < 4; i++) {
      // v21: cancel() uses named parameter
      await _notifications.cancel(id: '${medicationId}_$i'.hashCode);
    }
  }

  Future<void> cancelAppointmentAlert(String appointmentId) async {
    await _notifications.cancel(id: appointmentId.hashCode);
    await _notifications.cancel(id: '${appointmentId}_1h'.hashCode);
  }

  Future<void> cancelAll() async => _notifications.cancelAll();
}
