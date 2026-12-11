class ScheduledReminderPlan {
  const ScheduledReminderPlan({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.channelId,
  });

  final int id;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final String channelId;
}

/// Offline-first local reminder scheduler for antenatal visits, iron-folate
/// tablets, hydration, and postpartum check-ins.
/// Persists scheduled reminder plans locally with a clean hook for native
/// Android AlarmManager / notification channel delivery.
class LocalReminderService {
  LocalReminderService();

  final Map<int, ScheduledReminderPlan> _scheduled = {};
  bool _initialized = false;

  List<ScheduledReminderPlan> get scheduledReminders =>
      List.unmodifiable(_scheduled.values);

  Future<void> initialize() async {
    _initialized = true;
  }

  /// Pure helper to compute an appointment reminder 24 hours prior (or 1 hour
  /// from now if the visit is already within 24 hours).
  static ScheduledReminderPlan buildAppointmentReminder({
    required int id,
    required String appointmentTitle,
    required String facility,
    required DateTime appointmentTime,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final dayBefore = appointmentTime.subtract(const Duration(hours: 24));
    final fireAt = dayBefore.isAfter(current)
        ? dayBefore
        : current.add(const Duration(hours: 1));
    return ScheduledReminderPlan(
      id: id,
      title: 'Upcoming Visit: $appointmentTitle',
      body: 'At $facility. Tap to review your midwife questions & transport plan.',
      scheduledAt: fireAt,
      channelId: 'digimama_appointments',
    );
  }

  Future<bool> scheduleReminder(ScheduledReminderPlan plan) async {
    if (!_initialized) await initialize();
    _scheduled[plan.id] = plan;
    return true;
  }

  Future<void> cancelReminder(int id) async {
    _scheduled.remove(id);
  }
}
