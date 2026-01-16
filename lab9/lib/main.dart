import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_options.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';
import 'helpers/database_helper.dart';
import 'screens/home_screen.dart';
import 'screens/add_person_screen.dart';
import 'screens/edit_person_screen.dart';
import 'screens/view_person_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with explicit options (includes databaseURL)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase already initialized (hot restart), ignore error
    print('Firebase already initialized: $e');
  }

  if (kIsWeb) {
    // Initialize FFI for Web
    databaseFactory = databaseFactoryFfiWeb;
  }

  await DatabaseHelper().initDatabase();

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline-First App',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/add_person': (context) => const AddPersonScreen(),
        '/edit_person': (context) => const EditPersonScreen(),
        '/view_person': (context) => const ViewPersonScreen(),
      },
    );
  }
}
