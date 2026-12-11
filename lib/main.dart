import 'package:flutter/material.dart';
import 'screens/agenda_home_shell.dart';
import 'services/notification_service.dart';
import 'widgets/agenda_helpers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const AjandamApp());
}

class AjandamApp extends StatelessWidget {
  const AjandamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ajandam',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.accent,
          surface: AppColors.surface,
        ),
      ),
      home: const AgendaHomeShell(),
    );
  }
}