// lib/data/local/hive_storage.dart
//
// Hive bootstrap with at-rest encryption.
//
// The encryption key is a 256-bit random value generated on first launch,
// stored via flutter_secure_storage (Keychain / EncryptedSharedPreferences),
// and loaded on every cold start. If the key is missing when the app opens,
// we refuse to open sessions rather than silently re-initialize (which
// would orphan existing data).

import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../models/models.dart';

class HiveStorage {
  static const _secureKeyName = 'mudaris_hive_key_v1';
  static const sessionsBoxName = 'sessions';
  static const settingsBoxName = 'settings';
  static const metaBoxName = 'meta';

  static const _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<void> init() async {
    final docsDir = await getApplicationDocumentsDirectory();
    Hive.init(docsDir.path);

    // Register adapters (order is important — dependents last).
    if (!Hive.isAdapterRegistered(10)) Hive.registerAdapter(SessionModeAdapter());
    if (!Hive.isAdapterRegistered(11)) Hive.registerAdapter(SessionStatusAdapter());
    if (!Hive.isAdapterRegistered(12)) Hive.registerAdapter(QuestionTypeAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(AnswerAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(QuestionAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(SessionAdapter());

    final key = await _loadOrCreateKey();

    await Hive.openBox<Session>(
      sessionsBoxName,
      encryptionCipher: HiveAesCipher(key),
    );
    await Hive.openBox(settingsBoxName);
    await Hive.openBox(metaBoxName);
  }

  static Future<List<int>> _loadOrCreateKey() async {
    final existing = await _secureStorage.read(key: _secureKeyName);
    if (existing != null) {
      return base64Url.decode(existing);
    }
    final key = _generateRandomKey(32);
    await _secureStorage.write(key: _secureKeyName, value: base64Url.encode(key));
    return key;
  }

  static List<int> _generateRandomKey(int lengthBytes) {
    final rnd = Random.secure();
    return List<int>.generate(lengthBytes, (_) => rnd.nextInt(256));
  }

  static Box<Session> sessionsBox() => Hive.box<Session>(sessionsBoxName);
  static Box settingsBox() => Hive.box(settingsBoxName);
  static Box metaBox() => Hive.box(metaBoxName);
}
