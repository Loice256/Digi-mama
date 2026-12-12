import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../../shared/models/maternal_models.dart';

/// Offline-first SQLite database storing all maternal health records locally.
/// Falls back cleanly to an in-memory store on platforms without sqflite (e.g., Web/Widget tests).
class DigiMamaDatabase {
  DigiMamaDatabase._();
  static final DigiMamaDatabase instance = DigiMamaDatabase._();

  Database? _db;
  bool _inMemoryFallback = false;

  // In-memory fallback stores for Web or unit/widget tests
  UserProfile _memProfile = UserProfile.defaultDemo();
  final List<AppointmentRecord> _memAppointments = [];
  final List<BabyGrowthRecord> _memGrowth = [];
  final List<NutritionLogRecord> _memNutrition = [];
  final Map<String, int> _memHydration = {};
  final List<AshaMessageRecord> _memMessages = [];
  final List<AshaMemoryItem> _memMemories = [];
  final List<EmergencyContact> _memEmergencyContacts = [];
  final Set<String> _memCompletedLessons = {};
  final List<OfflineSyncItem> _memSyncQueue = [];

  Future<void> initialize({bool forceInMemory = false}) async {
    if (forceInMemory || kIsWeb) {
      _inMemoryFallback = true;
      _seedInMemoryDefaults();
      return;
    }

    try {
      final dbPath = await getDatabasesPath();
      final fullPath = p.join(dbPath, 'digimama_offline.db');
      _db = await openDatabase(
        fullPath,
        version: 3,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
      await _seedSqlDefaultsIfEmpty();
    } catch (_) {
      _inMemoryFallback = true;
      _seedInMemoryDefaults();
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profiles (
        id TEXT PRIMARY KEY,
        preferred_name TEXT NOT NULL,
        stage TEXT NOT NULL,
        estimated_due_date TEXT,
        baby_birth_date TEXT,
        baby_name TEXT,
        location TEXT,
        phone TEXT,
        language_code TEXT NOT NULL DEFAULT 'en',
        voice_enabled INTEGER NOT NULL DEFAULT 1,
        spoken_guidance_enabled INTEGER NOT NULL DEFAULT 1,
        voice_reminders_enabled INTEGER NOT NULL DEFAULT 0,
        high_contrast INTEGER NOT NULL DEFAULT 0,
        onboarding_complete INTEGER NOT NULL DEFAULT 0,
        onboarding_step INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE appointments (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        timing_label TEXT NOT NULL,
        scheduled_at TEXT,
        status TEXT NOT NULL,
        facility TEXT NOT NULL,
        next_action TEXT NOT NULL,
        detail TEXT NOT NULL,
        questions_json TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE baby_growth_records (
        id TEXT PRIMARY KEY,
        recorded_at TEXT NOT NULL,
        weight_kg REAL NOT NULL,
        height_cm REAL NOT NULL,
        head_circumference_cm REAL,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE nutrition_logs (
        id TEXT PRIMARY KEY,
        logged_at TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        food_summary TEXT NOT NULL,
        iron_folate_taken INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE hydration_logs (
        date_key TEXT PRIMARY KEY,
        cups_count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE asha_messages (
        id TEXT PRIMARY KEY,
        sender TEXT NOT NULL,
        text TEXT NOT NULL,
        created_at TEXT NOT NULL,
        suggest_care INTEGER NOT NULL DEFAULT 0,
        is_urgent INTEGER NOT NULL DEFAULT 0,
        screen_context TEXT NOT NULL DEFAULT 'asha'
      )
    ''');

    await db.execute('''
      CREATE TABLE learning_progress (
        lesson_id TEXT PRIMARY KEY,
        completed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE offline_sync_queue (
        id TEXT PRIMARY KEY,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        action TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        status TEXT NOT NULL,
        retry_count INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE asha_memories (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        content TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE emergency_contacts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        relationship TEXT NOT NULL,
        phone TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS asha_memories (
          id TEXT PRIMARY KEY,
          category TEXT NOT NULL,
          content TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS emergency_contacts (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          relationship TEXT NOT NULL,
          phone TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }
  }

  List<AshaMemoryItem> get _defaultMemories {
    final now = DateTime.now();
    return [
      AshaMemoryItem(
        id: 'mem-stage',
        category: 'stage',
        content: 'Currently in Week 16 (2nd trimester) of pregnancy',
        updatedAt: now,
      ),
      AshaMemoryItem(
        id: 'mem-visit',
        category: 'visit',
        content: 'Next antenatal visit at Kampala Women\'s Hospital (Thu, 10:30 AM)',
        updatedAt: now,
      ),
      AshaMemoryItem(
        id: 'mem-pref',
        category: 'preference',
        content: 'Prefers calm morning check-ins and gentle reminders',
        updatedAt: now,
      ),
      AshaMemoryItem(
        id: 'mem-care',
        category: 'care',
        content: 'Focusing on clean water, left-side rest, and iron-rich local meals',
        updatedAt: now,
      ),
    ];
  }

  List<AppointmentRecord> get _defaultMilestones => [
        const AppointmentRecord(
          id: 'anc-1',
          title: 'Antenatal Visit 1 & Baseline Check',
          timingLabel: 'Completed · Week 12',
          status: AppointmentStatus.completed,
          facility: 'Kawempe Community Health Clinic',
          nextAction: 'Maternity card updated',
          detail:
              'Blood pressure, haemoglobin check, iron-folate tablets started, and estimated due date confirmed.',
          questions: ['What is my blood pressure today?', 'When do I take iron-folate?'],
        ),
        AppointmentRecord(
          id: 'anc-2',
          title: 'Second Antenatal Visit & Scan',
          timingLabel: 'Scheduled · Thu, 10:30 AM',
          scheduledAt: DateTime.now().add(const Duration(days: 3)),
          status: AppointmentStatus.nextUp,
          facility: 'Kampala Women\'s Hospital',
          nextAction: 'Confirm transport',
          detail:
              'Review baby\'s growth and bone development, check blood pressure, and discuss any questions with your midwife.',
          questions: [
            'Is my baby growing well for this week?',
            'Which danger signs should I watch for?',
            'Do I need any blood or urine tests today?',
          ],
        ),
        const AppointmentRecord(
          id: 'birth-prep',
          title: 'Birth Preparedness & Companion Plan',
          timingLabel: 'Recommended · Week 28',
          status: AppointmentStatus.upcoming,
          facility: 'Midwife Sarah Nakato',
          nextAction: 'Plan your birth bag',
          detail:
              'Choose your birth companion, preferred health facility, emergency transport contact, and newborn essentials.',
        ),
        const AppointmentRecord(
          id: 'postnatal',
          title: 'Postnatal & Newborn 48-Hour Check',
          timingLabel: 'After delivery · Within 48 hrs',
          status: AppointmentStatus.upcoming,
          facility: 'Assigned Care Team',
          nextAction: 'Automatic CareLoop reminder',
          detail:
              'Gentle recovery check for mother, breastfeeding guidance, and essential newborn health checks.',
        ),
      ];

  void _seedInMemoryDefaults() {
    if (_memAppointments.isEmpty) {
      _memAppointments.addAll(_defaultMilestones);
    }
    if (_memMemories.isEmpty) {
      _memMemories.addAll(_defaultMemories);
    }
    if (_memGrowth.isEmpty) {
      final now = DateTime.now();
      _memGrowth.addAll([
        BabyGrowthRecord(
          id: 'g-1',
          recordedAt: now.subtract(const Duration(days: 30)),
          weightKg: 3.3,
          heightCm: 50.0,
          headCircumferenceCm: 34.5,
          notes: 'Birth / baseline measurement',
        ),
        BabyGrowthRecord(
          id: 'g-2',
          recordedAt: now.subtract(const Duration(days: 2)),
          weightKg: 4.4,
          heightCm: 54.2,
          headCircumferenceCm: 37.1,
          notes: 'Steady weight gain at clinic check',
        ),
      ]);
    }
  }

  Future<void> _seedSqlDefaultsIfEmpty() async {
    final db = _db;
    if (db == null) return;
    final profiles = await db.query('user_profiles');
    if (profiles.isEmpty) {
      await db.insert('user_profiles', UserProfile.defaultDemo().toMap());
    }
    final appts = await db.query('appointments');
    if (appts.isEmpty) {
      for (final item in _defaultMilestones) {
        await db.insert('appointments', item.toMap());
      }
    }
    final mems = await db.query('asha_memories');
    if (mems.isEmpty) {
      for (final item in _defaultMemories) {
        await db.insert('asha_memories', item.toMap());
      }
    }
  }

  // --- Profile ---
  Future<UserProfile> getProfile() async {
    if (_inMemoryFallback || _db == null) return _memProfile;
    final rows = await _db!.query('user_profiles', limit: 1);
    if (rows.isEmpty) {
      final demo = UserProfile.defaultDemo();
      await saveProfile(demo);
      return demo;
    }
    return UserProfile.fromMap(rows.first);
  }

  Future<void> saveProfile(UserProfile profile) async {
    if (_inMemoryFallback || _db == null) {
      _memProfile = profile;
      return;
    }
    await _db!.insert(
      'user_profiles',
      profile.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Appointments ---
  Future<List<AppointmentRecord>> getAppointments() async {
    if (_inMemoryFallback || _db == null) {
      return List.unmodifiable(_memAppointments);
    }
    final rows = await _db!.query('appointments');
    return rows.map(AppointmentRecord.fromMap).toList();
  }

  Future<void> upsertAppointment(AppointmentRecord record) async {
    if (_inMemoryFallback || _db == null) {
      _memAppointments.removeWhere((e) => e.id == record.id);
      _memAppointments.insert(0, record);
      return;
    }
    await _db!.insert(
      'appointments',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Baby Growth ---
  Future<List<BabyGrowthRecord>> getGrowthRecords() async {
    if (_inMemoryFallback || _db == null) {
      return List.unmodifiable(_memGrowth);
    }
    final rows = await _db!.query('baby_growth_records', orderBy: 'recorded_at ASC');
    return rows.map(BabyGrowthRecord.fromMap).toList();
  }

  Future<void> addGrowthRecord(BabyGrowthRecord record) async {
    if (_inMemoryFallback || _db == null) {
      _memGrowth.add(record);
      return;
    }
    await _db!.insert(
      'baby_growth_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Nutrition & Hydration ---
  Future<List<NutritionLogRecord>> getNutritionLogs() async {
    if (_inMemoryFallback || _db == null) {
      return List.unmodifiable(_memNutrition);
    }
    final rows = await _db!.query('nutrition_logs', orderBy: 'logged_at DESC');
    return rows.map(NutritionLogRecord.fromMap).toList();
  }

  Future<void> addNutritionLog(NutritionLogRecord record) async {
    if (_inMemoryFallback || _db == null) {
      _memNutrition.insert(0, record);
      return;
    }
    await _db!.insert(
      'nutrition_logs',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> getHydrationCups(String dateKey) async {
    if (_inMemoryFallback || _db == null) {
      return _memHydration[dateKey] ?? 3;
    }
    final rows = await _db!.query(
      'hydration_logs',
      where: 'date_key = ?',
      whereArgs: [dateKey],
    );
    if (rows.isEmpty) return 3;
    return (rows.first['cups_count'] as int?) ?? 0;
  }

  Future<void> setHydrationCups(String dateKey, int cups) async {
    if (_inMemoryFallback || _db == null) {
      _memHydration[dateKey] = cups;
      return;
    }
    await _db!.insert(
      'hydration_logs',
      {'date_key': dateKey, 'cups_count': cups},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Asha Messages ---
  Future<List<AshaMessageRecord>> getAshaMessages() async {
    if (_inMemoryFallback || _db == null) {
      return List.unmodifiable(_memMessages);
    }
    final rows = await _db!.query('asha_messages', orderBy: 'created_at ASC');
    return rows.map(AshaMessageRecord.fromMap).toList();
  }

  Future<void> addAshaMessage(AshaMessageRecord message) async {
    if (_inMemoryFallback || _db == null) {
      _memMessages.add(message);
      return;
    }
    await _db!.insert(
      'asha_messages',
      message.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearAshaMessages() async {
    if (_inMemoryFallback || _db == null) {
      _memMessages.clear();
      return;
    }
    await _db!.delete('asha_messages');
  }

  // --- Asha Editable Memory Notebook ---
  Future<List<AshaMemoryItem>> getAshaMemories() async {
    if (_inMemoryFallback || _db == null) {
      return List.unmodifiable(_memMemories);
    }
    final rows = await _db!.query('asha_memories', orderBy: 'updated_at DESC');
    return rows.map(AshaMemoryItem.fromMap).toList();
  }

  Future<void> upsertAshaMemory(AshaMemoryItem item) async {
    if (_inMemoryFallback || _db == null) {
      _memMemories.removeWhere((e) => e.id == item.id);
      _memMemories.insert(0, item);
      return;
    }
    await _db!.insert(
      'asha_memories',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAshaMemory(String id) async {
    if (_inMemoryFallback || _db == null) {
      _memMemories.removeWhere((e) => e.id == id);
      return;
    }
    await _db!.delete('asha_memories', where: 'id = ?', whereArgs: [id]);
  }

  // --- Learning Progress ---
  Future<Set<String>> getCompletedLessonIds() async {
    if (_inMemoryFallback || _db == null) {
      return Set.unmodifiable(_memCompletedLessons);
    }
    final rows = await _db!.query('learning_progress');
    return rows.map((r) => r['lesson_id'] as String).toSet();
  }

  Future<void> markLessonCompleted(String lessonId) async {
    if (_inMemoryFallback || _db == null) {
      _memCompletedLessons.add(lessonId);
      return;
    }
    await _db!.insert(
      'learning_progress',
      {
        'lesson_id': lessonId,
        'completed_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // --- Offline Sync Queue ---
  Future<List<OfflineSyncItem>> getSyncQueue() async {
    if (_inMemoryFallback || _db == null) {
      return List.unmodifiable(_memSyncQueue);
    }
    final rows = await _db!.query('offline_sync_queue', orderBy: 'created_at DESC');
    return rows.map(OfflineSyncItem.fromMap).toList();
  }

  Future<void> enqueueSync(OfflineSyncItem item) async {
    if (_inMemoryFallback || _db == null) {
      final exists = _memSyncQueue.any(
        (e) => e.entityType == item.entityType && e.entityId == item.entityId && e.status == 'pending',
      );
      if (!exists) _memSyncQueue.insert(0, item);
      return;
    }
    await _db!.insert(
      'offline_sync_queue',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateSyncStatus(String id, String status, int retryCount) async {
    if (_inMemoryFallback || _db == null) {
      final idx = _memSyncQueue.indexWhere((e) => e.id == id);
      if (idx != -1) {
        final cur = _memSyncQueue[idx];
        _memSyncQueue[idx] = OfflineSyncItem(
          id: cur.id,
          entityType: cur.entityType,
          entityId: cur.entityId,
          action: cur.action,
          payloadJson: cur.payloadJson,
          status: status,
          retryCount: retryCount,
          createdAt: cur.createdAt,
        );
      }
      return;
    }
    await _db!.update(
      'offline_sync_queue',
      {'status': status, 'retry_count': retryCount},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Emergency Contacts ---
  Future<List<EmergencyContact>> getEmergencyContacts() async {
    if (_inMemoryFallback || _db == null) {
      return List.unmodifiable(_memEmergencyContacts);
    }
    final rows =
        await _db!.query('emergency_contacts', orderBy: 'created_at ASC');
    return rows.map(EmergencyContact.fromMap).toList();
  }

  Future<void> upsertEmergencyContact(EmergencyContact contact) async {
    if (_inMemoryFallback || _db == null) {
      final idx =
          _memEmergencyContacts.indexWhere((e) => e.id == contact.id);
      if (idx == -1) {
        _memEmergencyContacts.add(contact);
      } else {
        _memEmergencyContacts[idx] = contact;
      }
      return;
    }
    await _db!.insert(
      'emergency_contacts',
      contact.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteEmergencyContact(String id) async {
    if (_inMemoryFallback || _db == null) {
      _memEmergencyContacts.removeWhere((e) => e.id == id);
      return;
    }
    await _db!.delete('emergency_contacts', where: 'id = ?', whereArgs: [id]);
  }

  /// Privacy export of all local maternal data as JSON.
  Future<String> exportAllLocalDataJson() async {
    final profile = await getProfile();
    final appointments = await getAppointments();
    final growth = await getGrowthRecords();
    final nutrition = await getNutritionLogs();
    final lessons = await getCompletedLessonIds();
    final memories = await getAshaMemories();
    final emergencyContacts = await getEmergencyContacts();
    return const JsonEncoder.withIndent('  ').convert({
      'exported_at': DateTime.now().toIso8601String(),
      'profile': profile.toMap(),
      'appointments': appointments.map((e) => e.toMap()).toList(),
      'baby_growth': growth.map((e) => e.toMap()).toList(),
      'nutrition_logs': nutrition.map((e) => e.toMap()).toList(),
      'completed_lessons': lessons.toList(),
      'asha_memories': memories.map((e) => e.toMap()).toList(),
      'emergency_contacts': emergencyContacts.map((e) => e.toMap()).toList(),
    });
  }

  /// Privacy reset: deletes all user-entered local records.
  Future<void> deleteAllUserData() async {
    if (_inMemoryFallback || _db == null) {
      _memProfile = UserProfile.defaultDemo();
      _memAppointments
        ..clear()
        ..addAll(_defaultMilestones);
      _memGrowth.clear();
      _memNutrition.clear();
      _memHydration.clear();
      _memMessages.clear();
      _memMemories
        ..clear()
        ..addAll(_defaultMemories);
      _memEmergencyContacts.clear();
      _memCompletedLessons.clear();
      _memSyncQueue.clear();
      return;
    }
    await _db!.delete('asha_messages');
    await _db!.delete('asha_memories');
    await _db!.delete('emergency_contacts');
    await _db!.delete('nutrition_logs');
    await _db!.delete('hydration_logs');
    await _db!.delete('baby_growth_records');
    await _db!.delete('learning_progress');
    await _db!.delete('offline_sync_queue');
    await _db!.delete('user_profiles');
    await _seedSqlDefaultsIfEmpty();
  }
}
