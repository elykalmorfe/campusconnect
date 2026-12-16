import "package:flutter/material.dart";
import "../services/api_service.dart";
import "announcements_screen.dart";
import "events_screen.dart";
import "schedule_screen.dart";
import "notifications_screen.dart";
import "profile_screen.dart";
import "../features/students/presentation/screens/student_list_screen.dart";

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _screenCount = 6;

  int _currentIndex = 0;
  int _unreadCount = 0;
  final List<Widget?> _screens = List<Widget?>.filled(_screenCount, null);

  @override
  void initState() {
    super.initState();
    _screens[0] = const AnnouncementsScreen();
    _loadUnreadCount();
  }

  Widget _buildScreen(int index) {
    switch (index) {
      case 0:
        return const AnnouncementsScreen();
      case 1:
        return const EventsScreen();
      case 2:
        return const ScheduleScreen();
      case 3:
        return NotificationsScreen(
          onNotificationRead: _onNotificationReadCallback,
        );
      case 4:
        return const StudentListScreen();
      case 5:
        return const ProfileScreen();
      default:
        throw RangeError.index(index, _screens);
    }
  }

  Future<void> _loadUnreadCount() async {
    try {
      final result = await ApiService().getNotifications();
      if (!mounted) return;
      setState(() {
        _unreadCount = result["unread_count"] as int? ?? 0;
      });
    } catch (_) {
      // silently fail — badge just shows 0
    }
  }

  void _onNotificationReadCallback() {
    setState(() {
      _unreadCount = (_unreadCount - 1).clamp(0, 999);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          for (final screen in _screens) screen ?? const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          _screens[index] ??= _buildScreen(index);
          setState(() => _currentIndex = index);
          if (index == 3) {
            _loadUnreadCount();
          }
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.campaign_outlined),
            selectedIcon: Icon(Icons.campaign),
            label: "Announce",
          ),
          const NavigationDestination(
            icon: Icon(Icons.event_outlined),
            selectedIcon: Icon(Icons.event),
            label: "Events",
          ),
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: "Schedule",
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _unreadCount > 0,
              label: Text("$_unreadCount"),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: _unreadCount > 0,
              label: Text("$_unreadCount"),
              child: const Icon(Icons.notifications),
            ),
            label: "Alerts",
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: "Students",
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
