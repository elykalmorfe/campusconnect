
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/student_provider.dart';
import '../../domain/entities/student.dart';

final singleStudentProvider =
    Provider.family<Student?, int>((ref, id) {
  final students = ref.watch(studentListProvider).students;

  for (final student in students) {
    if (student.id == id) return student;
  }

  return null;
});

class StudentDetailScreen extends ConsumerWidget {
  final int studentId;

  const StudentDetailScreen({
    super.key,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final student = ref.watch(
      singleStudentProvider(studentId),
    );

    if (student == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Student Details')),
        body: const Center(
          child: Text('Student not found.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(student.name),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(
              '/students/${student.id}/edit',
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              child: Text(
                student.name.isNotEmpty
                    ? student.name[0].toUpperCase()
                    : '?',
                style: const TextStyle(fontSize: 40),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Full Name'),
                    subtitle: Text(student.name),
                  ),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Email'),
                    subtitle: Text(student.email),
                  ),
                  ListTile(
                    leading: const Icon(Icons.school_outlined),
                    title: const Text('Course'),
                    subtitle: Text(student.course),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.format_list_numbered,
                    ),
                    title: const Text('Year Level'),
                    subtitle: Text('Year ${student.yearLevel}'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: const Text('Student Number'),
                    subtitle: Text(
                      student.studentNumber ?? '—',
                    ),
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.calendar_today_outlined,
                    ),
                    title: const Text('Enrolled'),
                    subtitle: Text(
                      '${student.createdAt.year}-'
                      '${student.createdAt.month.toString().padLeft(2, '0')}-'
                      '${student.createdAt.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
