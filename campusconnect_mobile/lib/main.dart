
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/api_constants.dart';
import 'features/students/data/models/student_model.dart';
import 'app/app.dart';

export 'app/app.dart' show CampusConnectApp;



final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConstants.load();

  // Initialize Hive for offline storage.
  await Hive.initFlutter();

  // Register the generated StudentModel adapter.
  Hive.registerAdapter(StudentModelAdapter());

  // Open the local student cache.
  await Hive.openBox<StudentModel>('students_cache');

  // Start the application with Riverpod.
  runApp(
    const ProviderScope(
      child: CampusConnectApp(),
    ),
  );
}
