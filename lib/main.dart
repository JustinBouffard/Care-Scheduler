import 'package:flutter/material.dart';

import 'core/services/activity_notifications.dart';
import 'core/services/demo_auth_service.dart';
import 'core/services/entry_database.dart';
import 'features/doctor/doctor_dashboard.dart';
import 'models/account_role.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  final EntryDatabase? database;
  final ActivityNotifications? notifications;

  const MyApp({super.key, this.database, this.notifications});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Patient Care',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: _DemoFlow(database: database, notifications: notifications),
    );
  }
}

enum _DemoScreen { login, main, doctor }

class _DemoFlow extends StatefulWidget {
  final EntryDatabase? database;
  final ActivityNotifications? notifications;

  const _DemoFlow({this.database, this.notifications});

  @override
  State<_DemoFlow> createState() => _DemoFlowState();
}

class _DemoFlowState extends State<_DemoFlow> {
  _DemoScreen _screen = _DemoScreen.login;
  late final DemoAuthService _authService;
  DemoAccount? _account;

  @override
  void initState() {
    super.initState();
    _authService = DemoAuthService(
      database: widget.database ?? EntryDatabase.instance,
    );
  }

  void _signIn(DemoAccount account) {
    setState(() {
      _account = account;
      _screen = account.role == AccountRole.doctor
          ? _DemoScreen.doctor
          : _DemoScreen.main;
    });
  }

  void _showLogin() {
    setState(() {
      _account = null;
      _screen = _DemoScreen.login;
    });
  }

  @override
  Widget build(BuildContext context) {
    return switch (_screen) {
      _DemoScreen.login => LoginScreen(
        authService: _authService,
        onLogin: _signIn,
      ),
      _DemoScreen.main => MainShell(
        patientId: _account!.patient!.id,
        patientName: _account!.patient!.name,
        database: widget.database,
        notifications: widget.notifications,
        onSignOut: _showLogin,
      ),
      _DemoScreen.doctor => DoctorDashboard(
        database: widget.database,
        notifications: widget.notifications,
        onSignOut: _showLogin,
      ),
    };
  }
}
