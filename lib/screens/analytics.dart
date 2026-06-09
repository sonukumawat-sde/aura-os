import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';
import 'dart:math' as math;

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ✅ FIX 1 — FutureBuilder rebuild issue:
  // _fetchAllData() ko directly future: mein dene se har setState() par
  // Firebase call dobara hoti thi. Ab initState mein ek baar cache ho jaati hai.
  late Future<Map<String, dynamic>> _dataFuture;

  String? get _uid => _auth.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _dataFuture = _fetchAllData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      body: Stack(
        children: [
          // NEON BACKGROUND
          Positioned(
            top: 50, left: -100,
            child: Container(
              width: 300, height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6C63FF).withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned(
            bottom: 200, right: -100,
            child: Container(
              width: 350, height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00D4FF).withValues(alpha: 0.1),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
            child: Container(color: Colors.black.withValues(alpha: 0.2)),
          ),

          // MAIN CONTENT
          SafeArea(
            child: Column(
              children: [
                // HEADER
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 20),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.1)),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 15),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("NEURAL ANALYTICS",
                              style: TextStyle(
                                  color: Color(0xFF00D4FF),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 4)),
                          SizedBox(height: 4),
                          Text("Data Mining",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),

                // CONTENT
                Expanded(
                  child: _uid == null
                      ? const Center(
                          child: Text("Connection Lost",
                              style: TextStyle(color: Colors.redAccent)))
                      : FutureBuilder(
                          // ✅ FIX 1 — cached future use ho rahi hai
                          future: _dataFuture,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: CircularProgressIndicator(
                                    color: Color(0xFF00D4FF)),
                              );
                            }

                            if (!snapshot.hasData) {
                              return const Center(
                                child: Text("No data available",
                                    style:
                                        TextStyle(color: Colors.white54)),
                              );
                            }

                            final data =
                                snapshot.data as Map<String, dynamic>;

                            return SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.only(
                                  left: 20, right: 20, bottom: 100),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  // ── LIFE SCORE + XP CARD ──────────────
                                  _buildLifeScoreCard(data),
                                  const SizedBox(height: 25),

                                  // ── TASKS STATS ───────────────────────
                                  _buildSectionHeader("TASK ANALYTICS",
                                      Icons.check_circle_outline_rounded,
                                      const Color(0xFF00D4FF)),
                                  const SizedBox(height: 15),
                                  _buildTasksCard(data),
                                  const SizedBox(height: 25),

                                  // ── HABITS STATS ──────────────────────
                                  _buildSectionHeader("HABIT MATRIX",
                                      Icons.local_fire_department_rounded,
                                      Colors.orangeAccent),
                                  const SizedBox(height: 15),
                                  _buildHabitsCard(data),
                                  const SizedBox(height: 25),

                                  // ── PLANS STATS ───────────────────────
                                  _buildSectionHeader("PLAN EXECUTION",
                                      Icons.map_rounded,
                                      const Color(0xFF6C63FF)),
                                  const SizedBox(height: 15),
                                  _buildPlansCard(data),
                                  const SizedBox(height: 25),

                                  // ── FOCUS DISTRIBUTION ────────────────
                                  _buildSectionHeader(
                                      "FOCUS DISTRIBUTION",
                                      Icons.pie_chart_outline_rounded,
                                      Colors.amberAccent),
                                  const SizedBox(height: 15),
                                  _buildFocusCard(data),
                                  const SizedBox(height: 25),

                                  // ── ACTIVITY HEATMAP ──────────────────
                                  _buildSectionHeader("30-DAY ACTIVITY",
                                      Icons.grid_view_rounded,
                                      const Color(0xFF00D4FF)),
                                  const SizedBox(height: 15),
                                  _buildHeatmapCard(data),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // FETCH ALL DATA FROM FIREBASE
  // =========================================================================
  Future<Map<String, dynamic>> _fetchAllData() async {
    // User profile
    final userDoc = await _db.collection('users').doc(_uid).get();
    final userData = userDoc.data() ?? {};

    // Tasks
    final tasksSnap = await _db
        .collection('users')
        .doc(_uid)
        .collection('tasks')
        .get();
    int totalTasks = tasksSnap.docs.length;
    int completedTasks = tasksSnap.docs.where((doc) {
      final d = doc.data();
      return d['isCompleted'] == true;
    }).length;
    int criticalTasks = tasksSnap.docs.where((doc) {
      final d = doc.data();
      return d['isCritical'] == true;
    }).length;

    // Habits
    final habitsSnap = await _db
        .collection('users')
        .doc(_uid)
        .collection('habits')
        .get();
    int totalHabits = habitsSnap.docs.length;
    int completedHabits = habitsSnap.docs.where((doc) {
      final d = doc.data();
      return d['isDoneToday'] == true;
    }).length;
    int totalStreak = habitsSnap.docs.fold(0, (int acc, doc) {
      final d = doc.data();
      return acc + (d['streak'] as int? ?? 0);
    });
    int maxStreak = habitsSnap.docs.fold(0, (max, doc) {
      final d = doc.data();
      int streak = d['streak'] as int? ?? 0;
      return streak > max ? streak : max;
    });

    // Plans
    final plansSnap = await _db
        .collection('users')
        .doc(_uid)
        .collection('plans')
        .get();
    int totalPlans = plansSnap.docs.length;
    int achievedPlans = plansSnap.docs.where((doc) {
      final d = doc.data();
      return d['status'] == 'Achieved';
    }).length;
    int inProgressPlans = plansSnap.docs.where((doc) {
      final d = doc.data();
      return d['status'] == 'In Progress';
    }).length;

    return {
      ...userData,
      'totalTasks': totalTasks,
      'completedTasks': completedTasks,
      'criticalTasks': criticalTasks,
      'totalHabits': totalHabits,
      'completedHabits': completedHabits,
      'totalStreak': totalStreak,
      'maxStreak': maxStreak,
      'totalPlans': totalPlans,
      'achievedPlans': achievedPlans,
      'inProgressPlans': inProgressPlans,
    };
  }

  // =========================================================================
  // LIFE SCORE CARD
  // =========================================================================
  Widget _buildLifeScoreCard(Map<String, dynamic> data) {
    double lifeScore = data.containsKey('lifeScore')
        ? (data['lifeScore'] as num).toDouble()
        : 85.0;
    int level = data['level'] ?? 1;
    int xp = data['xp'] ?? 0;
    int xpForNext = level * 1000;
    double xpProgress = (xp / xpForNext).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00D4FF).withValues(alpha: 0.15),
            const Color(0xFF6C63FF).withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
            color: const Color(0xFF00D4FF).withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("LIFE SCORE",
                      style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2)),
                  const SizedBox(height: 8),
                  Text(lifeScore.toStringAsFixed(1),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 48,
                          fontWeight: FontWeight.w900)),
                  const Text("/100",
                      style: TextStyle(
                          color: Color(0xFF00D4FF),
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("LEVEL $level",
                      style: const TextStyle(
                          color: Color(0xFF6C63FF),
                          fontSize: 22,
                          fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text("$xp / $xpForNext XP",
                      style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          // XP Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("XP PROGRESS",
                  style: TextStyle(
                      color: Colors.white38,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1)),
              const SizedBox(height: 8),
              Container(
                height: 8,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10)),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: xpProgress,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFF00D4FF)]),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                            color: const Color(0xFF00D4FF)
                                .withValues(alpha: 0.5),
                            blurRadius: 8)
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TASKS CARD
  // =========================================================================
  Widget _buildTasksCard(Map<String, dynamic> data) {
    int total = data['totalTasks'] ?? 0;
    int completed = data['completedTasks'] ?? 0;
    int critical = data['criticalTasks'] ?? 0;
    double rate = total > 0 ? (completed / total) : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15151E).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatBox("TOTAL", total.toString(),
                  const Color(0xFF00D4FF)),
              _buildStatBox("COMPLETED", completed.toString(),
                  Colors.greenAccent),
              _buildStatBox("CRITICAL", critical.toString(),
                  Colors.redAccent),
              _buildStatBox(
                  "RATE",
                  "${(rate * 100).toInt()}%",
                  const Color(0xFF6C63FF)),
            ],
          ),
          const SizedBox(height: 20),
          // Completion bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("COMPLETION RATE",
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1)),
                  Text("${(rate * 100).toInt()}%",
                      style: const TextStyle(
                          color: Colors.greenAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 6,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(10)),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: rate,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.greenAccent,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.greenAccent.withValues(alpha: 0.4),
                            blurRadius: 8)
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // HABITS CARD
  // =========================================================================
  Widget _buildHabitsCard(Map<String, dynamic> data) {
    int total = data['totalHabits'] ?? 0;
    int completed = data['completedHabits'] ?? 0;
    int maxStreak = data['maxStreak'] ?? 0;
    int totalStreak = data['totalStreak'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15151E).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatBox("TOTAL", total.toString(), Colors.orangeAccent),
          _buildStatBox(
              "TODAY", completed.toString(), const Color(0xFF00D4FF)),
          _buildStatBox(
              "BEST STREAK", "$maxStreak days", Colors.amberAccent),
          _buildStatBox("TOTAL XP",
              "${totalStreak * 20}", const Color(0xFF6C63FF)),
        ],
      ),
    );
  }

  // =========================================================================
  // PLANS CARD
  // =========================================================================
  Widget _buildPlansCard(Map<String, dynamic> data) {
    int total = data['totalPlans'] ?? 0;
    int achieved = data['achievedPlans'] ?? 0;
    int inProgress = data['inProgressPlans'] ?? 0;
    int pending = total - achieved - inProgress;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15151E).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatBox("TOTAL", total.toString(),
                  const Color(0xFF6C63FF)),
              _buildStatBox(
                  "ACHIEVED", achieved.toString(), Colors.greenAccent),
              _buildStatBox("IN PROGRESS", inProgress.toString(),
                  const Color(0xFF00D4FF)),
              _buildStatBox(
                  "PENDING", pending.toString(), Colors.white38),
            ],
          ),
          if (total > 0) ...[
            const SizedBox(height: 20),
            // Achievement bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("ACHIEVEMENT RATE",
                        style: TextStyle(
                            color: Colors.white38,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1)),
                    Text(
                        "${((achieved / total) * 100).toInt()}%",
                        style: const TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  height: 6,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10)),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (achieved / total).clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                              color: const Color(0xFF6C63FF)
                                  .withValues(alpha: 0.4),
                              blurRadius: 8)
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // FOCUS DISTRIBUTION CARD
  // =========================================================================
  Widget _buildFocusCard(Map<String, dynamic> data) {
    int focusWork = data['focusWork'] ?? 0;
    int focusLearning = data['focusLearning'] ?? 0;
    int focusHealth = data['focusHealth'] ?? 0;
    int total = focusWork + focusLearning + focusHealth;

    int percWork = total > 0 ? ((focusWork / total) * 100).toInt() : 0;
    int percLearn =
        total > 0 ? ((focusLearning / total) * 100).toInt() : 0;
    int percHealth =
        total > 0 ? ((focusHealth / total) * 100).toInt() : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15151E).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 110,
                height: 110,
                child: CustomPaint(
                  painter: _FocusRingPainter(
                      percWork: percWork,
                      percLearn: percLearn,
                      percHealth: percHealth),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("$total",
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900)),
                        const Text("TOTAL",
                            style: TextStyle(
                                color: Color(0xFF00D4FF),
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1)),
                      ],
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFocusLegend(
                      "WORK & BIZ", const Color(0xFF00D4FF), "$percWork%",
                      focusWork),
                  const SizedBox(height: 15),
                  _buildFocusLegend("LEARNING",
                      const Color(0xFF6C63FF), "$percLearn%", focusLearning),
                  const SizedBox(height: 15),
                  _buildFocusLegend(
                      "HEALTH", Colors.amberAccent, "$percHealth%",
                      focusHealth),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // HEATMAP CARD
  // =========================================================================
  Widget _buildHeatmapCard(Map<String, dynamic> data) {
    // ✅ FIX 2 — Heatmap crash fix:
    // Agar Firestore se 35 se kam elements aaye toh index out of range crash hoga.
    // Ab List.generate se safely 35 elements ensure ho rahe hain.
    List<dynamic> heatmapRaw = data.containsKey('heatmapData')
        ? data['heatmapData']
        : <dynamic>[];
    List<int> heatmap = List.generate(
      35,
      (i) => i < heatmapRaw.length ? (heatmapRaw[i] as int? ?? 0) : 0,
    );

    int activeDays = heatmap.where((v) => v > 0).length;
    int totalActivity = heatmap.fold(0, (int acc, v) => acc + v);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15151E).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatBox(
                  "ACTIVE DAYS", activeDays.toString(), const Color(0xFF00D4FF)),
              _buildStatBox("TOTAL ACTIONS", totalActivity.toString(),
                  const Color(0xFF6C63FF)),
            ],
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 35,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemBuilder: (context, index) {
              int level = heatmap[index];
              return Container(
                decoration: BoxDecoration(
                  color: _getHeatColor(level),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: level > 2
                      ? [
                          BoxShadow(
                              color: const Color(0xFF00D4FF)
                                  .withValues(alpha: 0.3),
                              blurRadius: 5)
                        ]
                      : [],
                ),
              );
            },
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Text("Less",
                  style: TextStyle(color: Colors.white38, fontSize: 10)),
              const SizedBox(width: 5),
              for (int i = 0; i <= 4; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                      color: _getHeatColor(i),
                      borderRadius: BorderRadius.circular(2)),
                ),
              const SizedBox(width: 5),
              const Text("More",
                  style: TextStyle(color: Colors.white38, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // HELPER WIDGETS
  // =========================================================================
  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 10),
      Text(title,
          style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 2)),
    ]);
  }

  Widget _buildStatBox(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w900)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 8,
                fontWeight: FontWeight.bold,
                letterSpacing: 1)),
      ],
    );
  }

  Widget _buildFocusLegend(
      String title, Color color, String percent, int count) {
    return Row(children: [
      Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: color.withValues(alpha: 0.5), blurRadius: 6)
              ])),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1)),
        Text("$percent  ($count actions)",
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.bold)),
      ]),
    ]);
  }

  Color _getHeatColor(int level) {
    if (level <= 0) return Colors.white.withValues(alpha: 0.03);
    if (level == 1) return const Color(0xFF00D4FF).withValues(alpha: 0.2);
    if (level == 2) return const Color(0xFF00D4FF).withValues(alpha: 0.5);
    if (level == 3) return const Color(0xFF00D4FF).withValues(alpha: 0.8);
    return const Color(0xFF00D4FF);
  }
}

// =========================================================================
// FOCUS RING PAINTER
// =========================================================================
class _FocusRingPainter extends CustomPainter {
  final int percWork;
  final int percLearn;
  final int percHealth;

  _FocusRingPainter(
      {required this.percWork,
      required this.percLearn,
      required this.percHealth});

  @override
  void paint(Canvas canvas, Size size) {
    Offset center = Offset(size.width / 2, size.height / 2);
    double radius = math.min(size.width / 2, size.height / 2);
    double strokeWidth = 10.0;

    canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.05)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth);

    if (percWork == 0 && percLearn == 0 && percHealth == 0) {
      _arc(canvas, center, radius, strokeWidth, -math.pi / 2,
          math.pi * 2, Colors.white.withValues(alpha: 0.1));
      return;
    }

    double total = math.pi * 2;
    double start = -math.pi / 2;

    if (percWork > 0) {
      double sweep = (percWork / 100) * total;
      _arc(canvas, center, radius, strokeWidth, start, sweep - 0.1,
          const Color(0xFF00D4FF));
      start += sweep;
    }
    if (percLearn > 0) {
      double sweep = (percLearn / 100) * total;
      _arc(canvas, center, radius, strokeWidth, start, sweep - 0.1,
          const Color(0xFF6C63FF));
      start += sweep;
    }
    if (percHealth > 0) {
      double sweep = (percHealth / 100) * total;
      _arc(canvas, center, radius, strokeWidth, start, sweep - 0.1,
          Colors.amberAccent);
    }
  }

  void _arc(Canvas canvas, Offset center, double radius,
      double strokeWidth, double start, double sweep, Color color) {
    if (sweep <= 0) return;
    canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start, sweep, false,
        Paint()
          ..color = color.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start, sweep, false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
