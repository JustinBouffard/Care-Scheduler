import 'package:flutter/material.dart';

import 'features/doctor/doctor_dashboard.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
      home: const _DemoFlow(),
    );
  }
}

enum _DemoScreen { login, main, doctor }

class _DemoFlow extends StatefulWidget {
  const _DemoFlow();

  @override
  State<_DemoFlow> createState() => _DemoFlowState();
}

class _DemoFlowState extends State<_DemoFlow> {
  _DemoScreen _screen = _DemoScreen.login;

  void _signIn(AccountRole role) {
    setState(() {
      _screen = role == AccountRole.doctor
          ? _DemoScreen.doctor
          : _DemoScreen.main;
    });
  }

  void _showLogin() {
    setState(() => _screen = _DemoScreen.login);
  }

  @override
  Widget build(BuildContext context) {
    return switch (_screen) {
      _DemoScreen.login => LoginScreen(onLogin: _signIn),
      _DemoScreen.main => MainShell(onSignOut: _showLogin),
      _DemoScreen.doctor => DoctorDashboard(onSignOut: _showLogin),
    };
  }
}
