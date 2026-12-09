import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../../models/account_role.dart';
import '../../models/patient.dart';
import 'entry_database.dart';

typedef DemoAccount = ({AccountRole role, Patient? patient});

class DemoAuthService {
  DemoAuthService({required this.database});

  static const _defaultAccounts = <String, (AccountRole, String)>{
    'patient.demo': (AccountRole.patient, 'Patient123!'),
    'doctor.demo': (AccountRole.doctor, 'Doctor123!'),
  };
  static final _passwordHasher = Pbkdf2.hmacSha256(
    iterations: 120000,
    bits: 256,
  );
  static final _random = Random.secure();

  final EntryDatabase database;

  Future<DemoAccount?> authenticate({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    await _ensureDefaultCredential(normalizedUsername);
    final credential = await database.getDemoCredential(normalizedUsername);
    if (credential == null) return null;

    final passwordHash = await _hashPassword(password, credential.salt);
    if (!_constantTimeEquals(passwordHash, credential.passwordHash)) {
      return null;
    }
    final role = AccountRole.values.byName(credential.role);
    Patient? patient;
    if (role == AccountRole.patient) {
      final patientId =
          credential.patientId ??
          (normalizedUsername == 'patient.demo' ? 'patient-x' : null);
      if (patientId == null) {
        throw StateError('Patient account has no associated profile.');
      }
      patient = await database.getPatient(patientId);
      if (patient == null) {
        throw StateError('Patient profile was not found.');
      }
    }
    return (role: role, patient: patient);
  }

  Future<bool> createAccount({
    required String username,
    required String password,
    required AccountRole role,
    PatientDraft? patient,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9._-]{3,40}$').hasMatch(normalizedUsername)) {
      throw ArgumentError(
        'Username must be 3-40 letters, numbers, dots, underscores or hyphens.',
      );
    }
    if (password.length < 8) {
      throw ArgumentError('Password must contain at least 8 characters.');
    }
    if (role == AccountRole.patient &&
        (patient == null ||
            patient.name.trim().isEmpty ||
            patient.age < 1 ||
            patient.age > 120)) {
      throw ArgumentError('A valid patient name and age are required.');
    }
    if (role == AccountRole.doctor && patient != null) {
      throw ArgumentError('Doctor accounts cannot have a patient profile.');
    }
    if (_defaultAccounts.containsKey(normalizedUsername) ||
        await database.getDemoCredential(normalizedUsername) != null) {
      return false;
    }

    final salt = _newSalt();
    final passwordHash = await _hashPassword(password, salt);
    return database.insertDemoCredential(
      username: normalizedUsername,
      role: role.name,
      salt: salt,
      passwordHash: passwordHash,
      patient: patient == null
          ? null
          : Patient(
              id: 'account-$normalizedUsername',
              name: patient.name.trim(),
              age: patient.age,
              detail: patient.detail.trim(),
            ),
    );
  }

  Future<bool> changePassword({
    required String username,
    required String currentPassword,
    required String newPassword,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    await _ensureDefaultCredential(normalizedUsername);
    final credential = await database.getDemoCredential(normalizedUsername);
    if (credential == null) return false;

    final currentPasswordHash = await _hashPassword(
      currentPassword,
      credential.salt,
    );
    if (!_constantTimeEquals(currentPasswordHash, credential.passwordHash)) {
      return false;
    }

    final salt = _newSalt();
    final passwordHash = await _hashPassword(newPassword, salt);
    await database.updateDemoPassword(
      username: normalizedUsername,
      previousSalt: credential.salt,
      previousHash: credential.passwordHash,
      salt: salt,
      passwordHash: passwordHash,
    );
    return true;
  }

  Future<void> _ensureDefaultCredential(String username) async {
    final defaultAccount = _defaultAccounts[username];
    if (defaultAccount == null ||
        await database.getDemoCredential(username) != null) {
      return;
    }

    final salt = _newSalt();
    final passwordHash = await _hashPassword(defaultAccount.$2, salt);
    await database.insertDemoCredential(
      username: username,
      role: defaultAccount.$1.name,
      salt: salt,
      passwordHash: passwordHash,
    );
  }

  String _newSalt() => List<int>.generate(
    16,
    (_) => _random.nextInt(256),
  ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

  Future<String> _hashPassword(String password, String salt) async {
    final secretKey = await _passwordHasher.deriveKeyFromPassword(
      password: password,
      nonce: List<int>.generate(
        salt.length ~/ 2,
        (index) =>
            int.parse(salt.substring(index * 2, index * 2 + 2), radix: 16),
      ),
    );
    final bytes = await secretKey.extractBytes();
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  bool _constantTimeEquals(String first, String second) {
    if (first.length != second.length) return false;
    var difference = 0;
    for (var index = 0; index < first.length; index++) {
      difference |= first.codeUnitAt(index) ^ second.codeUnitAt(index);
    }
    return difference == 0;
  }
}
