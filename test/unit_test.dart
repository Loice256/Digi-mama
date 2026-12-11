import 'package:digimama_app/core/database/digimama_database.dart';
import 'package:digimama_app/core/localization/app_localizations.dart';
import 'package:digimama_app/core/notifications/local_reminder_service.dart';
import 'package:digimama_app/core/offline/sync_service.dart';
import 'package:digimama_app/features/asha/asha_controller.dart';
import 'package:digimama_app/features/asha/asha_engine.dart';
import 'package:digimama_app/shared/models/maternal_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PregnancyCalculator', () {
    test('calculates Week 16 and 24 remaining weeks when EDD is 168 days away', () {
      final refDate = DateTime(2026, 6, 1);
      final edd = refDate.add(const Duration(days: 168));
      final metrics = PregnancyCalculator.calculate(
        estimatedDueDate: edd,
        referenceDate: refDate,
      );

      expect(metrics.completedWeeks, 16);
      expect(metrics.remainingWeeks, 24);
      expect(metrics.completedDays, 112);
      expect(metrics.remainingDays, 168);
      expect(metrics.trimester, 2);
      expect(metrics.trimesterLabel, '2nd');
      expect(metrics.progressPercent, 40);
    });

    test('calculates estimated due date from LMP using 280-day Naegele rule', () {
      final lmp = DateTime(2026, 1, 1);
      final edd = PregnancyCalculator.dueDateFromLmp(lmp);
      expect(edd.difference(lmp).inDays, 280);
    });
  });

  group('BabyAgeCalculator', () {
    test('computes days, weeks, and months accurately', () {
      final ref = DateTime(2026, 10, 1);
      final newborn = BabyAgeCalculator.calculate(
        birthDate: ref.subtract(const Duration(days: 10)),
        referenceDate: ref,
      );
      expect(newborn.ageInDays, 10);
      expect(newborn.displayAge, '10 days old');

      final infant = BabyAgeCalculator.calculate(
        birthDate: ref.subtract(const Duration(days: 95)),
        referenceDate: ref,
      );
      expect(infant.ageInMonths, 3);
      expect(infant.displayAge, '3 months old');
    });
  });

  group('Localization (English, Luganda, Swahili)', () {
    test('returns localized strings for all three languages', () {
      expect(const AppStrings(AppLanguage.en).navHome, 'Home');
      expect(const AppStrings(AppLanguage.lg).navHome, 'Awaka');
      expect(const AppStrings(AppLanguage.sw).navHome, 'Nyumbani');
      expect(const AppStrings(AppLanguage.lg).meetAsha, 'Sisisinkana Asha');
      expect(const AppStrings(AppLanguage.sw).meetAsha, 'Kutana na Asha');
    });
  });

  group('AshaCompanionEngine', () {
    final profile = UserProfile.defaultDemo();

    test('flags urgent warning signs and recommends immediate care', () {
      final reply = AshaCompanionEngine.respond(
        input: 'I have heavy bleeding and severe headache',
        profile: profile,
        language: AppLanguage.en,
        pregnancyWeek: 16,
      );
      expect(reply.isUrgent, isTrue);
      expect(reply.suggestCare, isTrue);
      expect(reply.text.toLowerCase(), contains('not a doctor'));
    });

    test('gives Ugandan nutrition guidance for food questions', () {
      final reply = AshaCompanionEngine.respond(
        input: 'What should I eat for iron today?',
        profile: profile,
        language: AppLanguage.en,
        pregnancyWeek: 16,
      );
      expect(reply.isUrgent, isFalse);
      expect(reply.text.toLowerCase(), contains('dodo'));
      expect(reply.recommendedRoute, 'nutrition');
    });

    test('triageMindDump returns one calm next step for fatigue', () {
      final result = AshaCompanionEngine.triageMindDump(
        input: 'My back is so tired and I have too much to do today',
        profile: profile,
        language: AppLanguage.en,
        pregnancyWeek: 16,
      );
      expect(result.isUrgent, isFalse);
      expect(result.doNowTitle.toLowerCase(), contains('rest'));
      expect(result.canWaitItems, isNotEmpty);
    });

    test('triageMindDump routes urgent warning signs immediately to care', () {
      final result = AshaCompanionEngine.triageMindDump(
        input: 'I have heavy bleeding and blurred vision',
        profile: profile,
        language: AppLanguage.en,
        pregnancyWeek: 16,
      );
      expect(result.isUrgent, isTrue);
      expect(result.doNowTitle.toLowerCase(), contains('clinic'));
    });
  });

  group('AshaController State Machine', () {
    test('handles all inputs and state transitions smoothly', () {
      final ctrl = AshaController();
      expect(ctrl.currentMood, AshaMood.idle);

      ctrl.isListening = true;
      expect(ctrl.currentMood, AshaMood.listening);

      ctrl.isThinking = true;
      expect(ctrl.isListening, isFalse);
      expect(ctrl.currentMood, AshaMood.thinking);

      ctrl.isSpeaking = true;
      expect(ctrl.isThinking, isFalse);
      expect(ctrl.currentMood, AshaMood.speaking);

      ctrl.celebrate();
      expect(ctrl.currentMood, AshaMood.celebrating);

      ctrl.resetToIdle();
      ctrl.isHappy = true;
      expect(ctrl.currentMood, AshaMood.happy);
      ctrl.dispose();
    });
  });

  group('LocalReminderService', () {
    test('schedules appointment reminder 24 hours before visit', () {
      final now = DateTime(2026, 8, 1, 9, 0);
      final visit = DateTime(2026, 8, 5, 10, 30);
      final plan = LocalReminderService.buildAppointmentReminder(
        id: 1,
        appointmentTitle: 'Second Antenatal Visit',
        facility: 'Kampala Women\'s Hospital',
        appointmentTime: visit,
        now: now,
      );
      expect(plan.scheduledAt, DateTime(2026, 8, 4, 10, 30));
      expect(plan.title, contains('Second Antenatal Visit'));
    });
  });

  group('DigiMamaDatabase & OfflineSyncService', () {
    test('persists local records and honestly queues sync when unconfigured', () async {
      final db = DigiMamaDatabase.instance;
      await db.initialize(forceInMemory: true);
      await db.deleteAllUserData();

      final updated = UserProfile.defaultDemo().copyWith(
        preferredName: 'Amina',
        languageCode: 'lg',
      );
      await db.saveProfile(updated);
      final loaded = await db.getProfile();
      expect(loaded.preferredName, 'Amina');
      expect(loaded.languageCode, 'lg');

      await db.markLessonCompleted('lesson-anc-prep');
      final lessons = await db.getCompletedLessonIds();
      expect(lessons, contains('lesson-anc-prep'));

      final sync = OfflineSyncService(database: db);
      await sync.enqueueMutation(
        entityType: 'user_profile',
        entityId: updated.id,
        action: 'upsert',
        payload: updated.toMap(),
      );
      final result = await sync.attemptSync();
      expect(result.synced, 0);
      expect(result.message, contains('Cloud sync is not configured'));

      // Asha editable notebook persistence
      final mem = AshaMemoryItem(
        id: 'test-mem-1',
        category: 'preference',
        content: 'Prefers evening check-ins',
        updatedAt: DateTime.now(),
      );
      await db.upsertAshaMemory(mem);
      final memories = await db.getAshaMemories();
      expect(memories.any((m) => m.id == 'test-mem-1'), isTrue);

      await db.deleteAshaMemory('test-mem-1');
      final afterDelete = await db.getAshaMemories();
      expect(afterDelete.any((m) => m.id == 'test-mem-1'), isFalse);
    });
  });
}
