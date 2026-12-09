import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../data/sample_entries.dart';
import '../../data/sample_patients.dart';
import '../../models/entry.dart';
import '../../models/patient.dart';

class EntryDatabase {
  EntryDatabase._({this._factory, this._databasePath});

  static final EntryDatabase instance = EntryDatabase._();

  factory EntryDatabase.forTesting({String? databasePath}) {
    sqfliteFfiInit();
    return EntryDatabase._(
      factory: databaseFactoryFfi,
      databasePath: databasePath ?? inMemoryDatabasePath,
    );
  }

  final DatabaseFactory? _factory;
  final String? _databasePath;
  Database? _database;

  Future<Database> get _db async {
    if (_database != null) return _database!;

    final factory = _factory ?? _platformDatabaseFactory();
    final databasePath =
        _databasePath ??
        path.join(await factory.getDatabasesPath(), 'care_scheduler.db');
    _database = await factory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 4,
        onCreate: _createDatabase,
        onUpgrade: _upgradeDatabase,
      ),
    );
    return _database!;
  }

  DatabaseFactory _platformDatabaseFactory() {
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    return databaseFactory;
  }

  Future<void> _createDatabase(Database db, int version) async {
    await _createPatientsTable(db);
    await _seedPatients(db);
    await _createActivitiesTable(db);
    await _createDemoCredentialsTable(db);

    final seedEntries = createSampleEntries();
    final batch = db.batch();
    for (final patient in samplePatients) {
      for (final entry in seedEntries) {
        batch.insert('activities', _toRow(patient.id, entry));
      }
    }
    await batch.commit(noResult: true);
  }

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createPatientsTable(db);
      await _seedPatients(db);
    }
    if (oldVersion < 3) {
      await _createDemoCredentialsTable(db);
    } else if (oldVersion < 4) {
      await db.execute(
        'ALTER TABLE demo_credentials ADD COLUMN patient_id TEXT',
      );
    }
  }

  Future<void> _createDemoCredentialsTable(Database db) async {
    await db.execute('''
      CREATE TABLE demo_credentials (
        username TEXT PRIMARY KEY COLLATE NOCASE,
        role TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        patient_id TEXT
      )
    ''');
  }

  Future<void> _createPatientsTable(Database db) async {
    await db.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        detail TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedPatients(Database db) async {
    final batch = db.batch();
    for (final patient in samplePatients) {
      batch.insert('patients', _patientToRow(patient));
    }
    await batch.commit(noResult: true);
  }

  Future<void> _createActivitiesTable(Database db) async {
    await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patient_id TEXT NOT NULL,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        scheduled_at INTEGER NOT NULL,
        location TEXT NOT NULL,
        dosage TEXT NOT NULL,
        instructions TEXT NOT NULL,
        description TEXT NOT NULL,
        status TEXT NOT NULL,
        patient_comment TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX activities_patient_time '
      'ON activities(patient_id, scheduled_at)',
    );
  }

  Future<List<Patient>> getPatients() async {
    final rows = await (await _db).query(
      'patients',
      orderBy: 'name COLLATE NOCASE',
    );
    return rows.map(_patientFromRow).toList();
  }

  Future<Patient?> getPatient(String patientId) async {
    final rows = await (await _db).query(
      'patients',
      where: 'id = ?',
      whereArgs: [patientId],
      limit: 1,
    );
    return rows.isEmpty ? null : _patientFromRow(rows.first);
  }

  Future<Patient> insertPatient(PatientDraft draft) async {
    final patient = Patient(
      id: 'patient-${DateTime.now().microsecondsSinceEpoch}',
      name: draft.name.trim(),
      age: draft.age,
      detail: draft.detail.trim(),
    );
    await (await _db).insert('patients', _patientToRow(patient));
    return patient;
  }

  Future<List<Entry>> getEntries(String patientId) async {
    final rows = await (await _db).query(
      'activities',
      where: 'patient_id = ?',
      whereArgs: [patientId],
      orderBy: 'scheduled_at ASC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<Entry> insertEntry(String patientId, Entry entry) async {
    final id = await (await _db).insert('activities', _toRow(patientId, entry));
    return entry.copyWith(id: id);
  }

  Future<Entry> updateEntry(String patientId, Entry entry) async {
    final id = entry.id;
    if (id == null) {
      throw StateError('Cannot update an activity without its database id.');
    }

    final affected = await (await _db).update(
      'activities',
      _toRow(patientId, entry),
      where: 'id = ? AND patient_id = ?',
      whereArgs: [id, patientId],
    );
    if (affected != 1) {
      throw StateError('The activity was not found in the database.');
    }
    return entry;
  }

  Future<void> deleteEntry(String patientId, Entry entry) async {
    final id = entry.id;
    if (id == null) {
      throw StateError('Cannot delete an activity without its database id.');
    }

    final affected = await (await _db).delete(
      'activities',
      where: 'id = ? AND patient_id = ?',
      whereArgs: [id, patientId],
    );
    if (affected != 1) {
      throw StateError('The activity was not found in the database.');
    }
  }

  Future<({String role, String salt, String passwordHash, String? patientId})?>
  getDemoCredential(String username) async {
    final rows = await (await _db).query(
      'demo_credentials',
      where: 'username = ?',
      whereArgs: [username.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;

    final row = rows.first;
    return (
      role: row['role']! as String,
      salt: row['password_salt']! as String,
      passwordHash: row['password_hash']! as String,
      patientId: row['patient_id'] as String?,
    );
  }

  Future<bool> insertDemoCredential({
    required String username,
    required String role,
    required String salt,
    required String passwordHash,
    Patient? patient,
  }) async {
    return (await _db).transaction((transaction) async {
      final normalizedUsername = username.trim().toLowerCase();
      final existing = await transaction.query(
        'demo_credentials',
        columns: ['username'],
        where: 'username = ?',
        whereArgs: [normalizedUsername],
        limit: 1,
      );
      if (existing.isNotEmpty) return false;
      await transaction.insert('demo_credentials', {
        'username': normalizedUsername,
        'role': role,
        'password_salt': salt,
        'password_hash': passwordHash,
        'patient_id': patient?.id,
      });
      if (patient != null) {
        await transaction.insert('patients', _patientToRow(patient));
      }
      return true;
    });
  }

  Future<void> updateDemoPassword({
    required String username,
    required String previousSalt,
    required String previousHash,
    required String salt,
    required String passwordHash,
  }) async {
    final updated = await (await _db).update(
      'demo_credentials',
      {'password_salt': salt, 'password_hash': passwordHash},
      where: 'username = ? AND password_salt = ? AND password_hash = ?',
      whereArgs: [username.trim().toLowerCase(), previousSalt, previousHash],
    );
    if (updated != 1) {
      throw StateError('Account changed while updating the password.');
    }
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Map<String, Object?> _toRow(String patientId, Entry entry) => {
    'patient_id': patientId,
    'title': entry.title,
    'type': entry.type.name,
    'scheduled_at': entry.when.millisecondsSinceEpoch,
    'location': entry.location,
    'dosage': entry.dosage,
    'instructions': entry.instructions,
    'description': entry.description,
    'status': entry.status.name,
    'patient_comment': entry.patientComment,
  };

  Map<String, Object?> _patientToRow(Patient patient) => {
    'id': patient.id,
    'name': patient.name,
    'age': patient.age,
    'detail': patient.detail,
  };

  Patient _patientFromRow(Map<String, Object?> row) => Patient(
    id: row['id']! as String,
    name: row['name']! as String,
    age: row['age']! as int,
    detail: row['detail']! as String,
  );

  Entry _fromRow(Map<String, Object?> row) => Entry(
    row['title']! as String,
    EntryType.values.byName(row['type']! as String),
    DateTime.fromMillisecondsSinceEpoch(row['scheduled_at']! as int),
    id: row['id']! as int,
    location: row['location']! as String,
    dosage: row['dosage']! as String,
    instructions: row['instructions']! as String,
    description: row['description']! as String,
    status: EntryStatus.values.byName(row['status']! as String),
    patientComment: row['patient_comment']! as String,
  );
}
