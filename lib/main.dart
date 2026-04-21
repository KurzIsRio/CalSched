
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:myapp/models/routine_task.dart';
import 'package:myapp/screens/home_screen.dart';
import 'package:myapp/services/notification_service.dart';

late Isar isar;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  final dir = await getApplicationDocumentsDirectory();
  isar = await Isar.open(
    [RoutineTaskSchema],
    directory: dir.path,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CalSched',
      theme: _buildTheme(),
      home: HomeScreen(isar: isar),
    );
  }

  ThemeData _buildTheme() {
    final baseTheme = ThemeData.light();
    return baseTheme.copyWith(
      scaffoldBackgroundColor: Colors.white,
      primaryColor: Colors.black,
      colorScheme: const ColorScheme.light(
        primary: Colors.black,
        secondary: Colors.blue,
      ),
      textTheme: GoogleFonts.latoTextTheme(baseTheme.textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
    );
  }
}
