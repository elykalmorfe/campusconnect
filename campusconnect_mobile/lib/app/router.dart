
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../main.dart';
import '../screens/login_screen.dart';
import '../features/students/presentation/screens/student_list_screen.dart';
import '../features/students/presentation/screens/student_form_screen.dart';
import '../features/students/presentation/screens/student_detail_screen.dart';
import '../features/students/presentation/providers/student_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: '/students',
    routes: [
      // Login Screen
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),

      // Student List Screen
      GoRoute(
        path: '/students',
        builder: (context, state) => const StudentListScreen(),
        routes: [
          // Create Student
          GoRoute(
            path: 'create',
            builder: (context, state) => const StudentFormScreen(),
          ),

          // Student Details
          GoRoute(
            path: ':id',
            builder: (context, state) {
              final id = int.parse(state.pathParameters['id']!);

              return StudentDetailScreen(studentId: id);
            },
            routes: [
              // Edit Student
              GoRoute(
                path: 'edit',
                builder: (context, state) {
                  final id = int.parse(state.pathParameters['id']!);

                  final student = ProviderScope.containerOf(context)
                      .read(studentListProvider)
                      .students
                      .firstWhere((s) => s.id == id);

                  return StudentFormScreen(student: student);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
