import 'dart:math';

import 'package:cryptography/cryptography.dart';

import '../../models/account_role.dart';
import 'entry_database.dart';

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

  Future<AccountRole?> authenticate({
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
    return AccountRole.values.byName(credential.role);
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
    await database.saveDemoCredential(
      username: normalizedUsername,
      role: credential.role,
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
    await database.saveDemoCredential(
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
