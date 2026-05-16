//import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mama_health/ui/reminders/reminder_service.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Localización en español mexicano
  await initializeDateFormatting('es_MX');

  // Firebase (comenta si no lo tienes configurado aún)
  //await Firebase.initializeApp();

  await ReminderService.initialize();

  runApp(
    const ProviderScope(
      child: MamaHealthApp(),
    ),
  );
}