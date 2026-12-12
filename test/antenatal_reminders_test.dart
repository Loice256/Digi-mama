import 'package:digimama_app/core/notifications/antenatal_reminder_planner.dart';
import 'package:digimama_app/core/notifications/local_reminder_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Fixed clock; each test picks the pregnancy week via the due date.
  final now = DateTime(2026, 12, 12, 7, 0);
  // [daysIn] = how many days into that week "now" falls.
  DateTime eddForWeek(int week, [int daysIn = 0]) =>
      DateTime(2026, 12, 12).add(Duration(days: 280 - week * 7 - daysIn));

  List<ScheduledReminderPlan> planFor(
    int week, {
    List visits = const [],
    int daysIn = 0,
  }) => AntenatalReminderPlanner.plan(
    now: now,
    isPregnant: true,
    estimatedDueDate: eddForWeek(week, daysIn),
    visits: [
      for (final v in visits)
        v as ({String title, String facility, DateTime at}),
    ],
  );

  test('daily iron and water reminders are planned for the next week', () {
    final plans = planFor(20);
    final iron = plans.where((p) => p.title == 'Iron & folic acid').toList();
    expect(iron.length, 7); // today 08:00 is still ahead at 07:00
    expect(iron.first.scheduledAt, DateTime(2026, 12, 12, 8));
    expect(
      plans.where((p) => p.category == ReminderCategory.hydration).length,
      greaterThanOrEqualTo(14),
    );
    expect(
      plans,
      everyElement(
        predicate<ScheduledReminderPlan>((p) => !p.scheduledAt.isBefore(now)),
      ),
    );
  });

  test('kick counts start only from week 28', () {
    expect(
      planFor(26).where((p) => p.title == 'Baby movement check').length,
      0,
    );
    expect(
      planFor(28).where((p) => p.title == 'Baby movement check').length,
      7,
    );
  });

  test('ANC contact week pops a visit suggestion right away', () {
    // Two days into week 20: its 09:30 slot has passed, so it pops now.
    final plans = planFor(20, daysIn: 2);
    final anc = plans.firstWhere((p) => p.title.contains('week 20'));
    expect(anc.category, ReminderCategory.visit);
    expect(anc.scheduledAt.difference(now).inSeconds, lessThan(60));
    // Week 20 also carries the tetanus suggestion.
    expect(plans.any((p) => p.title == 'Tetanus protection'), isTrue);
  });

  test('booked visit gets evening-before and 2-hours-before reminders', () {
    final visitAt = DateTime(2026, 12, 15, 10, 0);
    final plans = planFor(
      22,
      visits: [(title: 'ANC check', facility: 'Kawempe', at: visitAt)],
    );
    final visit = plans.where((p) => p.title.contains('ANC check')).toList();
    expect(visit.map((p) => p.scheduledAt), [
      DateTime(2026, 12, 14, 18, 0),
      DateTime(2026, 12, 15, 8, 0),
    ]);
  });

  test('not pregnant: only booked visits are reminded', () {
    final plans = AntenatalReminderPlanner.plan(
      now: now,
      isPregnant: false,
      estimatedDueDate: null,
      visits: const [],
    );
    expect(plans, isEmpty);
  });

  test('ids are stable across runs', () {
    expect(
      AntenatalReminderPlanner.stableId('iron-2026-12-12'),
      AntenatalReminderPlanner.stableId('iron-2026-12-12'),
    );
    expect(
      AntenatalReminderPlanner.stableId('a'),
      isNot(AntenatalReminderPlanner.stableId('b')),
    );
  });
}
