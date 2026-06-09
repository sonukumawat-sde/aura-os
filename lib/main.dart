import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

// SCREENS IMPORT
import 'screens/splash_screen.dart';
import 'screens/auth_gate.dart';
import 'screens/dashboard.dart';
import 'screens/tasks.dart';
import 'screens/habits.dart';
import 'screens/planner.dart';
import 'screens/ai_voice.dart';
import 'screens/profile.dart';
import 'screens/analytics.dart';
import 'screens/goals.dart';
import 'screens/calendar.dart';

// ✅ Global Notification Instance
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // ✅ Notifications init
  await _initNotifications();

  runApp(const AuraApp());
}

// =========================================================================
// ✅ NOTIFICATION SETUP
// =========================================================================
Future<void> _initNotifications() async {
  tz.initializeTimeZones();

  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const DarwinInitializationSettings iosSettings =
      DarwinInitializationSettings(
    requestAlertPermission: true,
    requestBadgePermission: true,
    requestSoundPermission: true,
  );

  const InitializationSettings initSettings = InitializationSettings(
    android: androidSettings,
    iOS: iosSettings,
  );

  await flutterLocalNotificationsPlugin.initialize(initSettings);

  // Android permission request
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();
}

// =========================================================================
// ✅ NOTIFICATION SERVICE — Poore app mein use karo
// =========================================================================
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // Notification channel details
  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'aura_channel',
    'AURA Notifications',
    channelDescription: 'AURA AI life coach notifications',
    importance: Importance.high,
    priority: Priority.high,
    color: Color(0xFF00D4FF),
    ledColor: Color(0xFF00D4FF),
    ledOnMs: 1000,
    ledOffMs: 500,
    enableLights: true,
    playSound: true,
  );

  static const NotificationDetails _notifDetails = NotificationDetails(
    android: _androidDetails,
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );

  // ── Show instant notification ──────────────────────────────────────────
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
  }) async {
    await flutterLocalNotificationsPlugin.show(
      id, title, body, _notifDetails,
    );
  }

  // ── Schedule daily notification ────────────────────────────────────────
  Future<void> scheduleDailyAt({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      _notifDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ── Cancel specific notification ───────────────────────────────────────
  Future<void> cancel(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  // ── Cancel all notifications ───────────────────────────────────────────
  Future<void> cancelAll() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  // ── Helper: next instance of time today/tomorrow ──────────────────────
  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}

// =========================================================================
// NOTIFICATION IDs (Constant — kabhi change mat karo)
// =========================================================================
class NotifIds {
  static const int morningReminder = 1;
  static const int eveningReminder = 2;
  static const int habitReminder = 3;
  static const int taskDeadline = 4;
  static const int streakAlert = 5;
}

class AuraApp extends StatelessWidget {
  const AuraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AURA AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF050508),
      ),
      home: const SplashScreen(),
    );
  }
}

class MainLifeOS extends StatefulWidget {
  const MainLifeOS({super.key});

  @override
  State<MainLifeOS> createState() => _MainLifeOSState();
}

class _MainLifeOSState extends State<MainLifeOS> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // ✅ Daily notifications schedule karo app start hone par
    _scheduleDefaultNotifications();
  }

  // ── Schedule karo default daily reminders ─────────────────────────────
  Future<void> _scheduleDefaultNotifications() async {
    final notif = NotificationService();

    // Subah 8 baje — task reminder
    await notif.scheduleDailyAt(
      id: NotifIds.morningReminder,
      title: "⚡ AURA Morning Protocol",
      body: "Good morning, Founder. Update your tasks and execute the plan.",
      hour: 8,
      minute: 0,
    );

    // Raat 9 baje — habit check
    await notif.scheduleDailyAt(
      id: NotifIds.eveningReminder,
      title: "🔥 AURA Evening Sync",
      body: "Complete your habits before the day ends. Streak must not break.",
      hour: 21,
      minute: 0,
    );
  }

  void _switchTab(int index) => setState(() => _currentIndex = index);

  void _signOut() async {
    await NotificationService().cancelAll(); // Logout par notifications cancel
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthGate()),
      (Route<dynamic> route) => false,
    );
  }

  List<Widget> get _pages => [
        DashboardScreen(onTabSwitch: _switchTab),
        const TasksScreen(),
        const HabitsScreen(),
        const PlannerScreen(),
      ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF050508),
        extendBody: true,
        drawer: _buildSystemDrawer(),
        body: _pages[_currentIndex],
        floatingActionButtonLocation:
            FloatingActionButtonLocation.centerDocked,
        floatingActionButton: GestureDetector(
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AIVoiceScreen())),
          child: Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF00D4FF)]),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.5),
                    blurRadius: 15)
              ],
            ),
            child: const Icon(Icons.mic_none_rounded,
                color: Colors.white, size: 32),
          ),
        ),
        bottomNavigationBar: BottomAppBar(
          color: const Color(0xFF15151E).withValues(alpha: 0.9),
          shape: const CircularNotchedRectangle(),
          notchMargin: 10,
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navIcon(Icons.dashboard_rounded, 0, "Dash"),
                _navIcon(Icons.check_circle_outline_rounded, 1, "Tasks"),
                const SizedBox(width: 40),
                _navIcon(Icons.local_fire_department_rounded, 2, "Habits"),
                _navIcon(Icons.auto_awesome_rounded, 3, "AI Plan"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSystemDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF0A0A0F).withValues(alpha: 0.98),
      child: Column(
        children: [
          // HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
                top: 70, bottom: 30, left: 20, right: 20),
            decoration: BoxDecoration(
              border: Border(
                  bottom: BorderSide(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.2))),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF6C63FF).withValues(alpha: 0.1),
                  Colors.transparent
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF00D4FF)]),
                  ),
                  child: const CircleAvatar(
                    radius: 35,
                    backgroundColor: Color(0xFF15151E),
                    backgroundImage: NetworkImage(
                        "https://ui-avatars.com/api/?name=Founder&background=6C63FF&color=fff&size=200"),
                  ),
                ),
                const SizedBox(height: 15),
                const Text("AURA OS",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1)),
                const SizedBox(height: 4),
                const Text("SYSTEM ARCHITECT",
                    style: TextStyle(
                        color: Color(0xFF00D4FF),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2)),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _drawerItem(Icons.home_rounded, "Dashboard",
                    "Life overview & stats", const Color(0xFF00D4FF), () {
                  Navigator.pop(context);
                  _switchTab(0);
                }),
                _drawerItem(Icons.auto_awesome_rounded, "AI Planner",
                    "Smart auto-planning", const Color(0xFF6C63FF), () {
                  Navigator.pop(context);
                  _switchTab(3);
                }),
                _drawerItem(Icons.check_circle_outline_rounded, "Tasks",
                    "Priority breakdown", const Color(0xFF00D4FF), () {
                  Navigator.pop(context);
                  _switchTab(1);
                }),
                _drawerItem(Icons.local_fire_department_rounded, "Habits",
                    "Consistency & streak", Colors.orangeAccent, () {
                  Navigator.pop(context);
                  _switchTab(2);
                }),
                _drawerItem(Icons.bar_chart_rounded, "Analytics",
                    "Behavior & insights", const Color(0xFF00D4FF), () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AnalyticsScreen()));
                }),

                _buildMenuDivider(),

                _drawerItem(Icons.track_changes_rounded, "Goals",
                    "Long-term planning", Colors.amberAccent, () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const GoalsScreen()));
                }),
                _drawerItem(Icons.calendar_month_rounded, "Calendar",
                    "Time Matrix", const Color(0xFF6C63FF), () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CalendarScreen()));
                }),

                _buildMenuDivider(),

                _drawerItem(Icons.person_outline_rounded, "Profile",
                    "User identity data", const Color(0xFF00D4FF), () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProfileScreen()));
                }),
                _drawerItem(Icons.settings_rounded, "Settings",
                    "App preferences", const Color(0xFF00D4FF), () {
                  Navigator.pop(context);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProfileScreen()));
                }),

                // ✅ Notification Test Button
                _drawerItem(
                    Icons.notifications_rounded,
                    "Test Notification",
                    "Send instant alert",
                    Colors.amberAccent, () async {
                  Navigator.pop(context);
                  await NotificationService().showInstant(
                    id: 99,
                    title: "⚡ AURA System Test",
                    body:
                        "Neural link active. Notifications are working, Founder.",
                  );
                }),

                _buildMenuDivider(),

                _drawerItem(Icons.help_outline_rounded, "Help & Support",
                    "System assistance", Colors.white54, () {
                  Navigator.pop(context);
                }),

                Padding(
                  padding: const EdgeInsets.only(
                      left: 20, right: 20, top: 10, bottom: 20),
                  child: GestureDetector(
                    onTap: _signOut,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                            color: Colors.redAccent.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout_rounded,
                              color: Colors.redAccent, size: 18),
                          SizedBox(width: 10),
                          Text("LOGOUT",
                              style: TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Divider(
          color: Colors.white10, height: 1, indent: 20, endIndent: 20),
    );
  }

  Widget _drawerItem(IconData icon, String title, String subtitle,
      Color iconColor, VoidCallback onTap) {
    return ListTile(
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            shape: BoxShape.circle),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(title,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: Colors.white38, fontSize: 9)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
          color: Colors.white24, size: 12),
      onTap: onTap,
    );
  }

  Widget _navIcon(IconData icon, int index, String label) {
    bool isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              color: isSelected
                  ? const Color(0xFF00D4FF)
                  : Colors.white38,
              size: 26,
              shadows: isSelected
                  ? [const Shadow(
                      color: Color(0xFF00D4FF), blurRadius: 10)]
                  : []),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                  color: isSelected
                      ? const Color(0xFF00D4FF)
                      : Colors.transparent,
                  fontSize: 9,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}