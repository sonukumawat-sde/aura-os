import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';
import '../services/database_service.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen>
    with TickerProviderStateMixin {
  final DatabaseService _dbService = DatabaseService();
  String _selectedTab = "Daily";
  final List<String> _tabs = ["Daily", "Weekly", "Monthly"];

  // =========================================================================
  // SMART DATE PICKER — Tab ke according
  // =========================================================================
  Future<String> _pickSmartDate(BuildContext context) async {
    DateTime now = DateTime.now();
    DateTime firstDate;
    DateTime lastDate;
    DateTime initialDate;

    if (_selectedTab == "Daily") {
      // Daily — sirf aaj ya kal
      firstDate = now;
      lastDate = now.add(const Duration(days: 1));
      initialDate = now;
    } else if (_selectedTab == "Weekly") {
      // Weekly — is hafte ke andar
      firstDate = now;
      lastDate = now.add(const Duration(days: 7));
      initialDate = now.add(const Duration(days: 3));
    } else {
      // Monthly — is mahine ke andar
      firstDate = now;
      lastDate = now.add(const Duration(days: 30));
      initialDate = now.add(const Duration(days: 15));
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF00D4FF),
              onPrimary: Colors.black,
              surface: Color(0xFF15151E),
              onSurface: Colors.white,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: const Color(0xFF15151E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.3)),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      // Format: "15 Jan 2025"
      List<String> months = [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
      ];
      return "${picked.day} ${months[picked.month - 1]} ${picked.year}";
    }

    // Default agar date pick nahi ki
    if (_selectedTab == "Daily") return "Today EOD";
    if (_selectedTab == "Weekly") return "This Week";
    return "This Month";
  }

  // =========================================================================
  // ADD PLAN DIALOG — Smart Date Picker ke saath
  // =========================================================================
  void _showAddPlanDialog() {
    final TextEditingController titleController = TextEditingController();
    String selectedDeadline = _selectedTab == "Daily"
        ? "Today EOD"
        : _selectedTab == "Weekly"
            ? "This Week"
            : "This Month";
    int selectedColor = 0xFF6C63FF;

    final List<int> planColors = [
      0xFF6C63FF,
      0xFF00D4FF,
      0xFFFF6B6B,
      0xFFFFD93D
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF15151E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.5)),
              ),
              title: const Text(
                "NEW TIMELINE PROTOCOL",
                style: TextStyle(
                    color: Color(0xFF6C63FF),
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // PLAN TITLE
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Plan Objective",
                        labelStyle:
                            const TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color:
                                    Colors.white.withValues(alpha: 0.2))),
                        focusedBorder: const UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: Color(0xFF6C63FF))),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // SMART DEADLINE PICKER
                    const Text("Deadline",
                        style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () async {
                        String picked =
                            await _pickSmartDate(context);
                        setDialogState(
                            () => selectedDeadline = picked);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFF6C63FF)
                                  .withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedDeadline,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                            ),
                            const Icon(Icons.calendar_month_rounded,
                                color: Color(0xFF6C63FF), size: 20),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // COLOR PICKER
                    const Text("Priority Color",
                        style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 15,
                      children: planColors.map((colorInt) {
                        return GestureDetector(
                          onTap: () => setDialogState(
                              () => selectedColor = colorInt),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Color(colorInt),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selectedColor == colorInt
                                    ? Colors.white
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("CANCEL",
                      style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        const Color(0xFF6C63FF).withValues(alpha: 0.2),
                    side: const BorderSide(color: Color(0xFF6C63FF)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      _dbService.addPlan(
                        type: _selectedTab,
                        title: titleController.text.trim(),
                        deadline: selectedDeadline,
                        colorValue: selectedColor,
                        subPlans: [],
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("INITIALIZE",
                      style: TextStyle(
                          color: Color(0xFF6C63FF),
                          fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // =========================================================================
  // REAL AI BREAKDOWN — Gemini se actual steps
  // =========================================================================
  Future<void> _runAIBreakdown(
      String planId, String planTitle, String deadline) async {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Center(
          child: Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xFF15151E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.3)),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFF00D4FF)),
                SizedBox(height: 20),
                Text(
                  "AI ANALYZING...",
                  style: TextStyle(
                    color: Color(0xFF00D4FF),
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Generating execution steps...",
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    try {
      List<Map<String, dynamic>> aiSteps =
          await _dbService.generateAIPlanBreakdown(
        planTitle: planTitle,
        deadline: deadline,
        planType: _selectedTab,
      );

      await _dbService.saveAIBreakdown(
        planId: planId,
        aiGeneratedSubPlans: aiSteps,
      );
    } catch (e) {
      // Error silently handled
    }

    if (mounted) Navigator.pop(context);
  }

  // =========================================================================
  // MANUAL SUBTASK DIALOG
  // =========================================================================
  void _showManualSubTaskDialog(
      String planId, List<dynamic> currentSubPlans) {
    final TextEditingController stepController =
        TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF15151E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
                color: const Color(0xFF6C63FF).withValues(alpha: 0.5)),
          ),
          title: const Text("ADD MANUAL STEP",
              style: TextStyle(
                  color: Color(0xFF6C63FF),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2)),
          content: TextField(
            controller: stepController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: "Step Description",
              labelStyle: const TextStyle(color: Colors.white54),
              enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.2))),
              focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF6C63FF))),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("CANCEL",
                  style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    const Color(0xFF6C63FF).withValues(alpha: 0.2),
                side: const BorderSide(color: Color(0xFF6C63FF)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                if (stepController.text.trim().isNotEmpty) {
                  _dbService.addManualSubPlan(
                    planId: planId,
                    currentSubPlans: currentSubPlans,
                    subPlanTitle: stepController.text.trim(),
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text("ADD",
                  style: TextStyle(
                      color: Color(0xFF6C63FF),
                      fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00D4FF).withValues(alpha: 0.15),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
            child:
                Container(color: Colors.black.withValues(alpha: 0.2)),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // HEADER
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("TIMELINE MATRIX",
                              style: TextStyle(
                                  color: Color(0xFF00D4FF),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 4)),
                          SizedBox(height: 5),
                          Text("Master Planner",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D4FF)
                              .withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: const Color(0xFF00D4FF)
                                  .withValues(alpha: 0.3)),
                        ),
                        child: const Icon(Icons.map_rounded,
                            color: Color(0xFF00D4FF), size: 24),
                      ),
                    ],
                  ),
                ),

                // TABS
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF15151E)
                        .withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  child: Row(
                    children: _tabs.map((tab) {
                      bool isSelected = _selectedTab == tab;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedTab = tab),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF00D4FF)
                                      .withValues(alpha: 0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF00D4FF)
                                    : Colors.transparent,
                              ),
                            ),
                            child: Center(
                              child: Text(tab,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white54,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  )),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // PLANS LIST
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _dbService.getPlans(_selectedTab),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFF00D4FF)));
                      }
                      if (snapshot.hasError) {
                        return const Center(
                            child: Text("System Error.",
                                style: TextStyle(
                                    color: Colors.redAccent)));
                      }
                      if (!snapshot.hasData ||
                          snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Text(
                            "NO ACTIVE $_selectedTab PLANS.\nTAP '+' TO INITIALIZE.",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2),
                          ),
                        );
                      }

                      final plans = snapshot.data!.docs;
                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(
                            left: 20, right: 20, bottom: 100),
                        itemCount: plans.length,
                        itemBuilder: (context, index) =>
                            _buildPlanAccordion(plans[index]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0, right: 10),
        child: GestureDetector(
          onTap: _showAddPlanDialog,
          child: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF00D4FF)]),
              boxShadow: [
                BoxShadow(
                    color:
                        const Color(0xFF00D4FF).withValues(alpha: 0.4),
                    blurRadius: 15)
              ],
            ),
            child: const Icon(Icons.add_rounded,
                color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // PLAN ACCORDION CARD
  // =========================================================================
  Widget _buildPlanAccordion(DocumentSnapshot doc) {
    String planId = doc.id;
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    String title =
        data.containsKey('title') ? data['title'] : 'Unknown Plan';
    String deadline =
        data.containsKey('deadline') ? data['deadline'] : 'No deadline';
    String status =
        data.containsKey('status') ? data['status'] : 'Pending';
    bool isExpanded =
        data.containsKey('isExpanded') ? data['isExpanded'] : false;
    int colorInt =
        data.containsKey('color') ? data['color'] : 0xFF6C63FF;
    List<dynamic> subPlans =
        data.containsKey('subPlans') ? data['subPlans'] : [];

    Color themeColor = Color(colorInt);
    int doneCount =
        subPlans.where((sub) => sub['isDone'] == true).length;
    double progress =
        subPlans.isNotEmpty ? (doneCount / subPlans.length) : 0.0;
    bool isFullyDone = progress == 1.0 && subPlans.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Dismissible(
        key: Key(planId),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => _dbService.deletePlan(planId),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(25)),
          child: const Icon(Icons.delete_outline_rounded,
              color: Colors.white, size: 30),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF15151E).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: isFullyDone
                  ? themeColor.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.05),
            ),
            boxShadow: isFullyDone
                ? [
                    BoxShadow(
                        color: themeColor.withValues(alpha: 0.1),
                        blurRadius: 20)
                  ]
                : [],
          ),
          child: Theme(
            data: Theme.of(context)
                .copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              initiallyExpanded: isExpanded,
              onExpansionChanged: (bool expanded) {
                String? uid =
                    FirebaseAuth.instance.currentUser?.uid;
                if (uid != null) {
                  FirebaseFirestore.instance
                      .collection('users')
                      .doc(uid)
                      .collection('plans')
                      .doc(planId)
                      .update({'isExpanded': expanded});
                }
              },
              tilePadding: const EdgeInsets.all(20),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: themeColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                              color: themeColor,
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1),
                        ),
                      ),
                      // DEADLINE BADGE
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D4FF)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: const Color(0xFF00D4FF)
                                  .withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                                color: Color(0xFF00D4FF), size: 10),
                            const SizedBox(width: 4),
                            Text(deadline,
                                style: const TextStyle(
                                    color: Color(0xFF00D4FF),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: TextStyle(
                      color:
                          isFullyDone ? Colors.white54 : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: isFullyDone
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: progress,
                            child: Container(
                              decoration: BoxDecoration(
                                color: themeColor,
                                borderRadius: BorderRadius.circular(2),
                                boxShadow: [
                                  BoxShadow(
                                      color: themeColor
                                          .withValues(alpha: 0.5),
                                      blurRadius: 5)
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "${(progress * 100).toInt()}%",
                        style: TextStyle(
                            color: themeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: Icon(
                isFullyDone
                    ? Icons.verified_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: isFullyDone ? themeColor : Colors.white54,
              ),
              children: [
                Container(
                  padding: const EdgeInsets.only(
                      left: 20, right: 20, bottom: 20),
                  child: Column(
                    children: [
                      const Divider(color: Colors.white12, height: 1),
                      const SizedBox(height: 15),
                      if (subPlans.isEmpty)
                        Column(
                          children: [
                            Text(
                              "No execution steps yet.",
                              style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.3),
                                  fontSize: 12),
                            ),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _runAIBreakdown(
                                        planId, title, deadline),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF00D4FF)
                                            .withValues(alpha: 0.1),
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        border: Border.all(
                                            color:
                                                const Color(0xFF00D4FF)
                                                    .withValues(
                                                        alpha: 0.3)),
                                      ),
                                      child: const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                              Icons.auto_awesome_rounded,
                                              color: Color(0xFF00D4FF),
                                              size: 16),
                                          SizedBox(width: 8),
                                          Text("AI BREAKDOWN",
                                              style: TextStyle(
                                                  color:
                                                      Color(0xFF00D4FF),
                                                  fontSize: 10,
                                                  fontWeight:
                                                      FontWeight.w900,
                                                  letterSpacing: 1)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () =>
                                        _showManualSubTaskDialog(
                                            planId, subPlans),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.05),
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        border: Border.all(
                                            color: Colors.white
                                                .withValues(alpha: 0.1)),
                                      ),
                                      child: const Center(
                                        child: Text("MANUAL SETUP",
                                            style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 10,
                                                fontWeight:
                                                    FontWeight.w900,
                                                letterSpacing: 1)),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            ...List.generate(subPlans.length, (index) {
                              bool isStepDone =
                                  subPlans[index]['isDone'] == true;
                              String stepTitle =
                                  subPlans[index]['title'];
                              return GestureDetector(
                                onTap: () =>
                                    _dbService.togglePlanSubTask(
                                  planId: planId,
                                  subPlans: subPlans,
                                  subTaskIndex: index,
                                ),
                                child: Container(
                                  margin:
                                      const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isStepDone
                                        ? Colors.white
                                            .withValues(alpha: 0.02)
                                        : Colors.white
                                            .withValues(alpha: 0.05),
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isStepDone
                                          ? themeColor
                                              .withValues(alpha: 0.3)
                                          : Colors.transparent,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isStepDone
                                            ? Icons.check_circle_rounded
                                            : Icons.circle_outlined,
                                        color: isStepDone
                                            ? themeColor
                                            : Colors.white38,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          stepTitle,
                                          style: TextStyle(
                                            color: isStepDone
                                                ? Colors.white54
                                                : Colors.white,
                                            fontSize: 12,
                                            decoration: isStepDone
                                                ? TextDecoration
                                                    .lineThrough
                                                : null,
                                            decorationColor:
                                                Colors.white38,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () => _showManualSubTaskDialog(
                                  planId, subPlans),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_rounded,
                                      color: themeColor, size: 16),
                                  const SizedBox(width: 5),
                                  Text("Add Step",
                                      style: TextStyle(
                                          color: themeColor,
                                          fontSize: 10,
                                          fontWeight:
                                              FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}