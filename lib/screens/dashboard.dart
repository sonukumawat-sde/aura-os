import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';
import 'dart:math' as math;

import 'profile.dart';
import 'analytics.dart';
import 'goals.dart';
import 'calendar.dart';
import 'ai_voice.dart';
import '../services/database_service.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? onTabSwitch;
  const DashboardScreen({super.key, this.onTabSwitch});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  late AnimationController _xpController;

  final DatabaseService _dbService = DatabaseService();
  bool _isStrictMode = true;
  bool _isRefreshingInsight = false;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
        vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _glowController, curve: Curves.easeInOut));
    _xpController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000));
  }

  @override
  void dispose() {
    _glowController.dispose();
    _xpController.dispose();
    super.dispose();
  }

  Future<void> _refreshAIInsight() async {
    setState(() => _isRefreshingInsight = true);
    await _dbService.generateAIInsight();
    if (mounted) setState(() => _isRefreshingInsight = false);
  }

  void _goTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  // =========================================================================
  // LEFT DRAWER
  // =========================================================================
  Widget _buildDrawer() {
    final email =
        FirebaseAuth.instance.currentUser?.email ?? "Neural Link Offline";

    return Drawer(
      backgroundColor: const Color(0xFF0D0D15),
      child: Stack(
        children: [
          Positioned(
            bottom: -80, left: -80,
            child: Container(
              width: 200, height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6C63FF).withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            top: 120, right: -40,
            child: Container(
              width: 130, height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00D4FF).withValues(alpha: 0.05),
              ),
            ),
          ),
          Column(
            children: [
              // HEADER
              Container(
                padding: const EdgeInsets.only(
                    top: 60, bottom: 28, left: 20, right: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF6C63FF).withValues(alpha: 0.18),
                      const Color(0xFF00D4FF).withValues(alpha: 0.04),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border(
                    bottom: BorderSide(
                        color: const Color(0xFF00D4FF).withValues(alpha: 0.2),
                        width: 1.5),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00D4FF).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border:
                            Border.all(color: const Color(0xFF00D4FF), width: 2),
                      ),
                      child: const Icon(Icons.dashboard_customize_rounded,
                          color: Color(0xFF00D4FF), size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("AURA OS",
                              style: TextStyle(
                                  color: Color(0xFF00D4FF),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 6)),
                          const Text("FOUNDER MENU",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2)),
                          const SizedBox(height: 4),
                          Text(email,
                              style: const TextStyle(
                                  color: Colors.white38,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // NAV ITEMS
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _buildDrawerNode(
                      Icons.dashboard_rounded, "Dashboard",
                      const Color(0xFF00D4FF),
                      () => Navigator.pop(context),
                    ),
                    _buildDrawerNode(
                      Icons.auto_awesome_rounded, "AI Planner",
                      const Color(0xFF6C63FF),
                      () {
                        Navigator.pop(context);
                        widget.onTabSwitch?.call(3);
                      },
                    ),
                    _buildDrawerNode(
                      Icons.check_circle_outline_rounded, "Tasks",
                      const Color(0xFF00D4FF),
                      () {
                        Navigator.pop(context);
                        widget.onTabSwitch?.call(1);
                      },
                    ),
                    _buildDrawerNode(
                      Icons.local_fire_department_rounded, "Habits",
                      Colors.orangeAccent,
                      () {
                        Navigator.pop(context);
                        widget.onTabSwitch?.call(2);
                      },
                    ),
                    _buildDrawerNode(
                      Icons.bar_chart_rounded, "Analytics",
                      const Color(0xFF6C63FF),
                      () {
                        Navigator.pop(context);
                        Future.delayed(const Duration(milliseconds: 250),
                            () => _goTo(const AnalyticsScreen()));
                      },
                    ),

                    _buildDrawerDivider(),

                    _buildDrawerNode(
                      Icons.track_changes_rounded, "Goals",
                      Colors.amberAccent,
                      () {
                        Navigator.pop(context);
                        Future.delayed(const Duration(milliseconds: 250),
                            () => _goTo(const GoalsScreen()));
                      },
                    ),
                    // ✅ Calendar properly linked
                    _buildDrawerNode(
                      Icons.calendar_month_rounded, "Calendar",
                      const Color(0xFF00D4FF),
                      () {
                        Navigator.pop(context);
                        Future.delayed(const Duration(milliseconds: 250),
                            () => _goTo(const CalendarScreen()));
                      },
                    ),
                    _buildDrawerNode(
                      Icons.mic_rounded, "AI Voice",
                      const Color(0xFF6C63FF),
                      () {
                        Navigator.pop(context);
                        Future.delayed(const Duration(milliseconds: 250),
                            () => _goTo(const AIVoiceScreen()));
                      },
                    ),

                    _buildDrawerDivider(),

                    _buildDrawerNode(
                      Icons.person_outline_rounded, "Profile",
                      const Color(0xFF6C63FF),
                      () {
                        Navigator.pop(context);
                        Future.delayed(const Duration(milliseconds: 250),
                            () => _goTo(const ProfileScreen()));
                      },
                    ),
                    _buildDrawerNode(
                      Icons.settings_rounded, "Settings",
                      Colors.white54,
                      () {
                        Navigator.pop(context);
                        Future.delayed(const Duration(milliseconds: 250),
                            () => _goTo(const ProfileScreen()));
                      },
                    ),

                    _buildDrawerDivider(),

                    _buildDrawerNode(
                      Icons.help_outline_rounded, "Help & Support",
                      Colors.white54,
                      () => Navigator.pop(context),
                    ),
                    _buildDrawerNode(
                      Icons.power_settings_new_rounded, "Terminate Link",
                      Colors.redAccent,
                      () async {
                        Navigator.pop(context);
                        await Future.delayed(
                            const Duration(milliseconds: 250));
                        await FirebaseAuth.instance.signOut();
                        if (mounted) {
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        }
                      },
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),

              // FOOTER
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: const [
                    Icon(Icons.verified_user_rounded,
                        color: Colors.greenAccent, size: 14),
                    SizedBox(width: 8),
                    Text("AURA SECURE SYSTEM // ACTIVE",
                        style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerNode(
      IconData icon, String title, Color color, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
      leading: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded,
          color: Colors.white10, size: 12),
    );
  }

  Widget _buildDrawerDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Divider(
          color: const Color(0xFF00D4FF).withValues(alpha: 0.1)),
    );
  }

  // =========================================================================
  // MAIN BUILD
  // =========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      drawer: _buildDrawer(),
      body: Stack(
        children: [
          // NEON BACKGROUND
          Positioned(
            top: 50, left: -100,
            child: Container(
              width: 350, height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned(
            bottom: 150, right: -120,
            child: Container(
              width: 400, height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00D4FF).withValues(alpha: 0.12),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
            child: Container(color: Colors.black.withValues(alpha: 0.5)),
          ),

          SafeArea(
            child: StreamBuilder<DocumentSnapshot>(
              stream: _dbService.getFounderProfile(),
              builder: (context, snapshot) {
                Map<String, dynamic>? data;
                if (snapshot.hasData && snapshot.data!.exists) {
                  data = snapshot.data!.data() as Map<String, dynamic>?;
                }

                double lifeScore = data?.containsKey('lifeScore') == true
                    ? (data!['lifeScore'] as num).toDouble()
                    : 85.0;
                int xp = data?['xp'] ?? 0;
                int level = data?['level'] ?? 1;

                List<dynamic> heatmapRaw =
                    data?.containsKey('heatmapData') == true
                        ? data!['heatmapData']
                        : List.generate(35, (i) => 0);
                List<int> heatmapData = List.generate(
                  35,
                  (i) => i < heatmapRaw.length
                      ? (heatmapRaw[i] as int? ?? 0)
                      : 0,
                );

                int focusWork = data?['focusWork'] ?? 0;
                int focusLearning = data?['focusLearning'] ?? 0;
                int focusHealth = data?['focusHealth'] ?? 0;
                int totalFocus = focusWork + focusLearning + focusHealth;
                int percWork = totalFocus > 0
                    ? ((focusWork / totalFocus) * 100).toInt()
                    : 0;
                int percLearn = totalFocus > 0
                    ? ((focusLearning / totalFocus) * 100).toInt()
                    : 0;
                int percHealth = totalFocus > 0
                    ? ((focusHealth / totalFocus) * 100).toInt()
                    : 0;

                String aiInsight = data?.containsKey('aiInsight') == true
                    ? data!['aiInsight']
                    : "System Synchronized. Execute Protocols.";

                int xpForNext = level * 1000;
                double xpProgress = (xp / xpForNext).clamp(0.0, 1.0);
                _xpController.animateTo(xpProgress,
                    duration: const Duration(milliseconds: 1500),
                    curve: Curves.easeOutCubic);

                String scoreInt = lifeScore.truncate().toString();
                String scoreDec =
                    ".${((lifeScore - lifeScore.truncate()) * 10).truncate()}";

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(
                      left: 22, right: 22, top: 20, bottom: 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── HEADER ────────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Builder(
                            builder: (ctx) => Container(
                              decoration: BoxDecoration(
                                color:
                                    Colors.white.withValues(alpha: 0.05),
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white
                                        .withValues(alpha: 0.1)),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.menu_open_rounded,
                                    color: Colors.white, size: 24),
                                onPressed: () =>
                                    Scaffold.of(ctx).openDrawer(),
                              ),
                            ),
                          ),
                          const Column(
                            children: [
                              Text("AURA OS",
                                  style: TextStyle(
                                      color: Color(0xFF00D4FF),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 8)),
                              Text("SYSTEM ARCHITECT",
                                  style: TextStyle(
                                      color: Colors.white24,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 3)),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => _goTo(const ProfileScreen()),
                            child: Container(
                              width: 46, height: 46,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: const Color(0xFF00D4FF)
                                        .withValues(alpha: 0.4),
                                    width: 1.5),
                                gradient: const LinearGradient(colors: [
                                  Color(0xFF6C63FF),
                                  Color(0xFF00D4FF)
                                ]),
                              ),
                              child: const Center(
                                child: Icon(Icons.person_rounded,
                                    color: Colors.white, size: 22),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),

                      // ── LIFE SCORE CARD ───────────────────────────────
                      AnimatedBuilder(
                        animation: _glowAnimation,
                        builder: (context, child) => Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(35),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(35),
                            border: Border.all(
                              color: const Color(0xFF00D4FF).withValues(
                                  alpha: 0.3 * _glowAnimation.value),
                              width: 2,
                            ),
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF00D4FF)
                                    .withValues(alpha: 0.1),
                                Colors.transparent,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00D4FF).withValues(
                                    alpha:
                                        0.05 * _glowAnimation.value),
                                blurRadius: 30,
                                spreadRadius: 5,
                              )
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text("NEURAL LIFE SCORE",
                                      style: TextStyle(
                                          color: Colors.white38,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 3)),
                                  const SizedBox(height: 10),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline:
                                        TextBaseline.alphabetic,
                                    children: [
                                      Text(scoreInt,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 62,
                                              fontWeight:
                                                  FontWeight.w900)),
                                      Text(scoreDec,
                                          style: const TextStyle(
                                              color: Color(0xFF00D4FF),
                                              fontSize: 28,
                                              fontWeight:
                                                  FontWeight.bold)),
                                    ],
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00D4FF)
                                      .withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.bolt_rounded,
                                    color: Color(0xFF00D4FF), size: 48),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 45),

                      // ── LEVEL & XP ────────────────────────────────────
                      _buildSectionTitle(
                          "OPERATIONAL STATUS",
                          Icons.military_tech_rounded),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: const Color(0xFF15151E)
                              .withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text("LEVEL $level",
                                        style: const TextStyle(
                                            color: Color(0xFF00D4FF),
                                            fontSize: 28,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1)),
                                    const Text("SYSTEM ARCHITECT PRO",
                                        style: TextStyle(
                                            color: Colors.white38,
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1)),
                                  ],
                                ),
                                const Icon(Icons.psychology_rounded,
                                    color: Color(0xFF6C63FF), size: 35),
                              ],
                            ),
                            const SizedBox(height: 25),
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text("$xp XP",
                                    style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold)),
                                Text("$xpForNext XP (Next)",
                                    style: const TextStyle(
                                        color: Colors.white24,
                                        fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            AnimatedBuilder(
                              animation: _xpController,
                              builder: (context, child) => ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: LinearProgressIndicator(
                                  value: _xpController.value,
                                  backgroundColor: Colors.white
                                      .withValues(alpha: 0.05),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                          Color(0xFF00D4FF)),
                                  minHeight: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 45),

                      // ── BADGES ────────────────────────────────────────
                      _buildSectionTitle(
                          "UNLOCKED PROTOCOLS",
                          Icons.workspace_premium_rounded),
                      const SizedBox(height: 15),
                      SizedBox(
                        height: 110,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          children: [
                            _buildBadge("FOUNDER",
                                Icons.rocket_launch_rounded,
                                const Color(0xFF00D4FF)),
                            if (level >= 2)
                              _buildBadge("STREAK",
                                  Icons.local_fire_department_rounded,
                                  Colors.orangeAccent),
                            if (level >= 5)
                              _buildBadge("DEEP WORK",
                                  Icons.center_focus_strong_rounded,
                                  const Color(0xFF6C63FF)),
                            if (level >= 10)
                              _buildBadge("ARCHITECT",
                                  Icons.architecture_rounded,
                                  Colors.amberAccent),
                          ],
                        ),
                      ),
                      const SizedBox(height: 45),

                      // ── HEATMAP ───────────────────────────────────────
                      _buildSectionTitle(
                          "30-DAY ACTIVITY MATRIX",
                          Icons.grid_view_rounded),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFF15151E)
                              .withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05)),
                        ),
                        child: Column(
                          children: [
                            GridView.builder(
                              shrinkWrap: true,
                              physics:
                                  const NeverScrollableScrollPhysics(),
                              itemCount: 35,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                              ),
                              itemBuilder: (context, index) {
                                int l = heatmapData[index];
                                return Container(
                                  decoration: BoxDecoration(
                                    color: l <= 0
                                        ? Colors.white
                                            .withValues(alpha: 0.03)
                                        : const Color(0xFF00D4FF)
                                            .withValues(alpha: l * 0.22),
                                    borderRadius:
                                        BorderRadius.circular(7),
                                    boxShadow: l > 2
                                        ? [
                                            BoxShadow(
                                              color: const Color(
                                                      0xFF00D4FF)
                                                  .withValues(alpha: 0.25),
                                              blurRadius: 5,
                                            )
                                          ]
                                        : [],
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                const Text("Less",
                                    style: TextStyle(
                                        color: Colors.white24,
                                        fontSize: 10)),
                                const SizedBox(width: 5),
                                ...List.generate(
                                  5,
                                  (i) => Container(
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 2),
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: i == 0
                                          ? Colors.white
                                              .withValues(alpha: 0.03)
                                          : const Color(0xFF00D4FF)
                                              .withValues(alpha: i * 0.22),
                                      borderRadius:
                                          BorderRadius.circular(3),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Text("More",
                                    style: TextStyle(
                                        color: Colors.white24,
                                        fontSize: 10)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 45),

                      // ── AI DAILY INSIGHT ──────────────────────────────
                      AnimatedBuilder(
                        animation: _glowAnimation,
                        builder: (context, child) => Container(
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF)
                                .withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(35),
                            border: Border.all(
                              color: const Color(0xFF6C63FF).withValues(
                                  alpha: 0.3 * _glowAnimation.value),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C63FF).withValues(
                                    alpha:
                                        0.08 * _glowAnimation.value),
                                blurRadius: 20,
                              )
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF6C63FF)
                                      .withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                    Icons.auto_awesome_rounded,
                                    color: Color(0xFF00D4FF),
                                    size: 24),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text("AI NEURAL INSIGHT",
                                            style: TextStyle(
                                                color: Color(0xFF00D4FF),
                                                fontSize: 10,
                                                fontWeight:
                                                    FontWeight.w900,
                                                letterSpacing: 2)),
                                        GestureDetector(
                                          onTap: _isRefreshingInsight
                                              ? null
                                              : _refreshAIInsight,
                                          child: Container(
                                            padding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF00D4FF)
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      10),
                                              border: Border.all(
                                                color:
                                                    const Color(0xFF00D4FF)
                                                        .withValues(
                                                            alpha: 0.3),
                                              ),
                                            ),
                                            child: _isRefreshingInsight
                                                ? const SizedBox(
                                                    width: 12,
                                                    height: 12,
                                                    child:
                                                        CircularProgressIndicator(
                                                      color:
                                                          Color(0xFF00D4FF),
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : const Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .auto_awesome_rounded,
                                                        color: Color(
                                                            0xFF00D4FF),
                                                        size: 12,
                                                      ),
                                                      SizedBox(width: 4),
                                                      Text("GENERATE",
                                                          style: TextStyle(
                                                              color: Color(
                                                                  0xFF00D4FF),
                                                              fontSize: 9,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900,
                                                              letterSpacing:
                                                                  1)),
                                                    ],
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(aiInsight,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 13,
                                            height: 1.6,
                                            fontWeight: FontWeight.w500)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 45),

                      // ── FOCUS DISTRIBUTION ────────────────────────────
                      _buildSectionTitle(
                          "FOCUS DISTRIBUTION",
                          Icons.pie_chart_rounded),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(35),
                        decoration: BoxDecoration(
                          color: const Color(0xFF15151E)
                              .withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(35),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05)),
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            SizedBox(
                              width: 130,
                              height: 130,
                              child: CustomPaint(
                                painter: _SciFiRingPainter(
                                  percWork: percWork,
                                  percLearn: percLearn,
                                  percHealth: percHealth,
                                ),
                                child: const Center(
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Text("100%",
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 20,
                                              fontWeight:
                                                  FontWeight.w900)),
                                      Text("SYNCED",
                                          style: TextStyle(
                                              color: Color(0xFF00D4FF),
                                              fontSize: 8,
                                              fontWeight:
                                                  FontWeight.bold,
                                              letterSpacing: 2)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLegend("WORK",
                                    const Color(0xFF00D4FF), "$percWork%"),
                                const SizedBox(height: 14),
                                _buildLegend("LEARN",
                                    const Color(0xFF6C63FF),
                                    "$percLearn%"),
                                const SizedBox(height: 14),
                                _buildLegend(
                                    "HEALTH",
                                    Colors.amberAccent,
                                    "$percHealth%"),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 45),

                      // ── PERSONALITY TOGGLE ────────────────────────────
                      _buildSectionTitle(
                          "SYSTEM PERSONALITY", Icons.tune_rounded),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF15151E)
                              .withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: 0.05)),
                        ),
                        child: Row(
                          children: [
                            _buildToggleBtn(
                              "STRICT",
                              Icons.military_tech_rounded,
                              _isStrictMode,
                              () => setState(() => _isStrictMode = true),
                              const Color(0xFF6C63FF),
                            ),
                            _buildToggleBtn(
                              "CASUAL",
                              Icons.coffee_rounded,
                              !_isStrictMode,
                              () => setState(() => _isStrictMode = false),
                              const Color(0xFF00D4FF),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // HELPER WIDGETS
  // =========================================================================
  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(children: [
      Icon(icon, color: const Color(0xFF6C63FF), size: 22),
      const SizedBox(width: 12),
      Text(title,
          style: const TextStyle(
              color: Colors.white38,
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 2)),
    ]);
  }

  Widget _buildBadge(String title, IconData icon, Color color) {
    return Container(
      width: 95,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF15151E).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _buildLegend(String label, Color color, String pct) {
    return Row(children: [
      Container(
          width: 13, height: 13,
          decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: 0.4), blurRadius: 8)
              ])),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w900)),
        Text(pct,
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      ]),
    ]);
  }

  Widget _buildToggleBtn(String label, IconData icon, bool isActive,
      VoidCallback onTap, Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isActive ? color.withValues(alpha: 0.2) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: isActive ? color : Colors.transparent),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  color: isActive ? Colors.white : Colors.white24,
                  size: 20),
              const SizedBox(width: 10),
              Text(label,
                  style: TextStyle(
                      color: isActive ? Colors.white : Colors.white24,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5)),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// SCI-FI RING PAINTER
// =========================================================================
class _SciFiRingPainter extends CustomPainter {
  final int percWork;
  final int percLearn;
  final int percHealth;

  _SciFiRingPainter(
      {required this.percWork,
      required this.percLearn,
      required this.percHealth});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2);
    const sw = 14.0;

    canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.05)
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw);

    if (percWork == 0 && percLearn == 0 && percHealth == 0) {
      _arc(canvas, center, radius, sw, -math.pi / 2, math.pi * 2,
          Colors.white.withValues(alpha: 0.1));
      return;
    }

    double start = -math.pi / 2;
    if (percWork > 0) {
      final sweep = (percWork / 100) * math.pi * 2;
      _arc(canvas, center, radius, sw, start, sweep - 0.05,
          const Color(0xFF00D4FF));
      start += sweep;
    }
    if (percLearn > 0) {
      final sweep = (percLearn / 100) * math.pi * 2;
      _arc(canvas, center, radius, sw, start, sweep - 0.05,
          const Color(0xFF6C63FF));
      start += sweep;
    }
    if (percHealth > 0) {
      final sweep = (percHealth / 100) * math.pi * 2;
      _arc(canvas, center, radius, sw, start, sweep - 0.05,
          Colors.amberAccent);
    }
  }

  void _arc(Canvas canvas, Offset center, double radius, double sw,
      double start, double sweep, Color color) {
    if (sweep <= 0) return;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
        rect, start, sweep, false,
        Paint()
          ..color = color.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw + 4
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawArc(
        rect, start, sweep, false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}