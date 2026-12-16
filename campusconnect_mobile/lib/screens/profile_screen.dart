import 'dart:async';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  bool _isSaving = false;
  String? _error;
  final _nameController = TextEditingController();
  final _studentIdController = TextEditingController();
  Timer? _saveDebounce;
  bool _isApplyingUser = false;
  bool _saveAgain = false;
  int _editRevision = 0;
  String _saveStatus = 'Changes save automatically.';

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onProfileChanged);
    _studentIdController.addListener(_onProfileChanged);
    _loadUser();
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _nameController.removeListener(_onProfileChanged);
    _studentIdController.removeListener(_onProfileChanged);
    _nameController.dispose();
    _studentIdController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    // 1. Show cached data instantly (no spinner for the name/email)
    final cached = await AuthService().getCachedUser();
    if (cached != null && mounted) _applyUser(cached);

    // 2. Refresh from API in background
    try {
      final fresh = await AuthService().getMe();
      if (mounted) _applyUser(fresh);
    } on DioException catch (_) {} // silently fail — show cached data
  }

  void _applyUser(Map<String, dynamic> user) {
    setState(() {
      _user = user;
    });
    if (_editRevision == 0) {
      _isApplyingUser = true;
      _nameController.text = user['name'] as String? ?? '';
      _studentIdController.text = user['student_id'] as String? ?? '';
      _isApplyingUser = false;
    }
  }

  void _onProfileChanged() {
    if (_isApplyingUser || _user == null) return;
    _editRevision++;
    _saveDebounce?.cancel();
    setState(() {
      _error = null;
      _saveStatus = 'Unsaved changes';
    });
    _saveDebounce = Timer(const Duration(milliseconds: 700), _saveProfile);
  }

  Future<void> _saveProfile() async {
    _saveDebounce = null;
    if (_user == null) return;
    if (_isSaving) {
      _saveAgain = true;
      return;
    }

    final revision = _editRevision;
    final name = _nameController.text.trim();
    final studentId = _studentIdController.text.trim();
    final currentName = _user!['name'] as String? ?? '';
    final currentStudentId = _user!['student_id'] as String? ?? '';
    if (name == currentName && studentId == currentStudentId) {
      setState(() => _saveStatus = 'Saved to database');
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
      _saveStatus = 'Saving...';
    });

    try {
      final updated = await AuthService().updateProfile(
        name: name,
        studentId: studentId,
      );
      if (mounted) {
        setState(() {
          _user = updated;
          _saveStatus = revision == _editRevision
              ? 'Saved to database'
              : 'Unsaved changes';
        });
      }
    } on DioException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.response?.data?["message"] as String? ??
              "Could not save your profile.";
          _saveStatus = 'Not saved';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Could not save your profile: $e';
          _saveStatus = 'Not saved';
        });
      }
    } finally {
      if (mounted) {
        final saveAgain = _saveAgain;
        _saveAgain = false;
        setState(() => _isSaving = false);
        if (saveAgain) unawaited(_saveProfile());
      }
    }
  }

  void _saveProfileNow() {
    _saveDebounce?.cancel();
    _saveDebounce = null;
    unawaited(_saveProfile());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _user == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Avatar
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: const Color(0xFF1565C0),
                    child: Text(
                      (_user!['name'] as String? ?? '?').isNotEmpty
                          ? (_user!['name'] as String)[0].toUpperCase()
                          : '?',
                      style: const TextStyle(fontSize: 40, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _user!['role'] as String? ?? 'student',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_error != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  Row(
                    children: [
                      if (_isSaving)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      if (_isSaving) const SizedBox(width: 8),
                      Expanded(child: Text(_saveStatus)),
                      if (_error != null)
                        TextButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          child: const Text('Retry'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Fields
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    key: ValueKey(_user!['email']),
                    initialValue: _user!['email'] as String? ?? '',
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _studentIdController,
                    decoration: const InputDecoration(
                      labelText: 'Student ID',
                      prefixIcon: Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _saveProfileNow,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Update Profile'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Logout button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _handleLogout(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text('Sign Out'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (ok != true) return;
    try {
      await AuthService().logout();
    } catch (_) {}
    if (context.mounted) {
      context.go('/login');
    }
  }
}
