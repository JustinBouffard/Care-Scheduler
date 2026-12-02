import 'screens/login_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';

// MainShell()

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
      home: const MainShell(),
      // Register the screens the sidebar links to, e.g.:
      // routes: {
      //   '/appointments': (_) => const AppointmentsScreen(),
      //   '/medications': (_) => const MedicationsScreen(),
      // },
    );
  }
}
