// lib/data/repositories/session_repository.dart

import 'package:hive/hive.dart';
import '../local/hive_storage.dart';
import '../models/models.dart';

class SessionRepository {
  Box<Session> get _box => HiveStorage.sessionsBox();

  Future<Session> create(Session session) async {
    await _box.put(session.id, session);
    return session;
  }

  Future<void> update(Session session) async {
    session.updatedAt = DateTime.now();
    await _box.put(session.id, session);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> deleteAll() async {
    await _box.clear();
  }

  Session? getById(String id) => _box.get(id);

  List<Session> listRecent({int limit = 20}) {
    final items = _box.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items.take(limit).toList();
  }

  /// Commit an answer for a given question inside a session. Persists
  /// atomically to survive a crash mid-save.
  Future<void> commitAnswer({
    required String sessionId,
    required String questionId,
    required String text,
    required double sttConfidence,
    bool isFinal = true,
  }) async {
    final session = _box.get(sessionId);
    if (session == null) throw StateError('Session not found: $sessionId');

    final q = session.questions.firstWhere(
      (q) => q.id == questionId,
      orElse: () => throw StateError('Question not found: $questionId'),
    );

    if (q.answer == null) {
      q.answer = Answer.create(
        text: text,
        sttConfidence: sttConfidence,
        isFinal: isFinal,
      );
    } else {
      q.answer!
        ..text = text
        ..sttConfidence = sttConfidence
        ..isFinal = isFinal
        ..updatedAt = DateTime.now();
    }

    session.status = SessionStatus.inProgress;
    session.updatedAt = DateTime.now();
    await _box.put(sessionId, session);
  }

  Future<void> deleteAnswer({
    required String sessionId,
    required String questionId,
  }) async {
    final session = _box.get(sessionId);
    if (session == null) return;
    final q = session.questions.firstWhere(
      (q) => q.id == questionId,
      orElse: () => throw StateError('Question not found'),
    );
    q.answer = null;
    session.updatedAt = DateTime.now();
    await _box.put(sessionId, session);
  }
}
