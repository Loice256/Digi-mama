import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';
import '../../shared/models/maternal_models.dart';
import '../database/digimama_database.dart';

/// Clean backend integration boundary.
/// Until a verified HTTPS backend is configured, sync remains honestly queued
/// locally and NEVER fakes a "Synced" confirmation.
abstract class SyncBackendClient {
  bool get isConfigured;
  Future<bool> pushMutation(OfflineSyncItem item);
}

class UnconfiguredSyncBackend implements SyncBackendClient {
  const UnconfiguredSyncBackend();

  @override
  bool get isConfigured => false;

  @override
  Future<bool> pushMutation(OfflineSyncItem item) async => false;
}

class SyncRunResult {
  const SyncRunResult({
    required this.attempted,
    required this.synced,
    required this.failed,
    required this.message,
  });

  final int attempted;
  final int synced;
  final int failed;
  final String message;
}

class OfflineSyncService {
  OfflineSyncService({
    required this.database,
    SyncBackendClient? backendClient,
  }) : _backend = backendClient ?? const UnconfiguredSyncBackend();

  final DigiMamaDatabase database;
  final SyncBackendClient _backend;
  static const _uuid = Uuid();

  Future<void> enqueueMutation({
    required String entityType,
    required String entityId,
    required String action,
    required Map<String, Object?> payload,
  }) async {
    final item = OfflineSyncItem(
      id: _uuid.v4(),
      entityType: entityType,
      entityId: entityId,
      action: action,
      payloadJson: jsonEncode(payload),
      status: 'pending',
      retryCount: 0,
      createdAt: DateTime.now(),
    );
    await database.enqueueSync(item);
  }

  Future<SyncRunResult> attemptSync() async {
    final queue = await database.getSyncQueue();
    final pending = queue.where((e) => e.status != 'synced').toList();

    if (pending.isEmpty) {
      return const SyncRunResult(
        attempted: 0,
        synced: 0,
        failed: 0,
        message: 'All local records are safely stored on this device.',
      );
    }

    if (!_backend.isConfigured) {
      return SyncRunResult(
        attempted: 0,
        synced: 0,
        failed: 0,
        message:
            '${pending.length} record(s) saved locally. Cloud sync is not configured yet — your data stays safe offline.',
      );
    }

    List<ConnectivityResult> connectivity;
    try {
      connectivity = await Connectivity().checkConnectivity();
    } catch (_) {
      connectivity = [ConnectivityResult.none];
    }

    if (connectivity.every((c) => c == ConnectivityResult.none)) {
      return SyncRunResult(
        attempted: 0,
        synced: 0,
        failed: 0,
        message:
            'No internet connection. ${pending.length} record(s) remain queued safely offline.',
      );
    }

    var synced = 0;
    var failed = 0;
    for (final item in pending) {
      final ok = await _backend.pushMutation(item);
      if (ok) {
        await database.updateSyncStatus(item.id, 'synced', item.retryCount);
        synced++;
      } else {
        await database.updateSyncStatus(item.id, 'failed', item.retryCount + 1);
        failed++;
      }
    }

    return SyncRunResult(
      attempted: pending.length,
      synced: synced,
      failed: failed,
      message: failed == 0
          ? 'Synced $synced record(s) with DigiMama Care Server.'
          : 'Synced $synced, $failed pending retry.',
    );
  }
}
