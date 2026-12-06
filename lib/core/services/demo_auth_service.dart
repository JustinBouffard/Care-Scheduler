import '../../models/account_role.dart';

class DemoAuthService {
  const DemoAuthService._();

  static AccountRole? authenticate({
    required String username,
    required String password,
  }) {
    if (username.trim().toLowerCase() == 'patient.demo' &&
        password == 'Patient123!') {
      return AccountRole.patient;
    }
    if (username.trim().toLowerCase() == 'doctor.demo' &&
        password == 'Doctor123!') {
      return AccountRole.doctor;
    }
    return null;
  }
}
