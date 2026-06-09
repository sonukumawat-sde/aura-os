import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;
  String _selectedType = "Short Term";

  final List<String> _types = ["Short Term", "Long Term"];

  final List<String> _categories = [
    "Health",
    "Work",
    "Learning",
    "Finance",
    "Personal",
    "Other"
  ];

  final Map<String, Color> _categoryColors = {
    "Health": Colors.greenAccent,
    "Work": const Color(0xFF00D4FF),
    "Learning": const Color(0xFF6C63FF),
    "Finance": Colors.amberAccent,
    "Personal": Colors.pinkAccent,
    "Other": Colors.white54,
  };

  final Map<String, IconData> _categoryIcons = {
    "Health": Icons.favorite_rounded,
    "Work": Icons.work_rounded,
    "Learning": Icons.menu_book_rounded,
    "Finance": Icons.account_balance_wallet_rounded,
    "Personal": Icons.person_rounded,
    "Other": Icons.star_rounded,
  };

  // =========================================================================
  // ADD GOAL DIALOG
  // =========================================================================
  void _showAddGoalDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    String selectedCategory = "Work";
    DateTime selectedDeadline = _selectedType == "Short Term"
        ? DateTime.now().add(const Duration(days: 14))
        : DateTime.now().add(const Duration(days: 180));
    int selectedTarget = 100;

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
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.5)),
              ),
              title: Row(
                children: [
                  Icon(Icons.track_changes_rounded,
                      color: const Color(0xFF00D4FF), size: 20),
                  const SizedBox(width: 10),
                  Text(
                    "NEW ${_selectedType.toUpperCase()} GOAL",
                    style: const TextStyle(
                        color: Color(0xFF00D4FF),
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TITLE
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Goal Title",
                        labelStyle:
                            const TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color:
                                    Colors.white.withValues(alpha: 0.2))),
                        focusedBorder: const UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: Color(0xFF00D4FF))),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // DESCRIPTION
                    TextField(
                      controller: descController,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: "Description (optional)",
                        labelStyle:
                            const TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                                color:
                                    Colors.white.withValues(alpha: 0.2))),
                        focusedBorder: const UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: Color(0xFF00D4FF))),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // CATEGORY
                    const Text("Category",
                        style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((cat) {
                        bool isSelected = selectedCategory == cat;
                        Color catColor =
                            _categoryColors[cat] ?? Colors.white54;
                        return GestureDetector(
                          onTap: () => setDialogState(
                              () => selectedCategory = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? catColor.withValues(alpha: 0.2)
                                  : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: isSelected
                                      ? catColor
                                      : Colors.white
                                          .withValues(alpha: 0.1)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                    _categoryIcons[cat] ??
                                        Icons.star_rounded,
                                    color: isSelected
                                        ? catColor
                                        : Colors.white38,
                                    size: 14),
                                const SizedBox(width: 5),
                                Text(cat,
                                    style: TextStyle(
                                        color: isSelected
                                            ? catColor
                                            : Colors.white38,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // TARGET %
                    const Text("Target Progress",
                        style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [100, 75, 50, 25].map((target) {
                        bool isSelected = selectedTarget == target;
                        return GestureDetector(
                          onTap: () => setDialogState(
                              () => selectedTarget = target),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF00D4FF)
                                      .withValues(alpha: 0.2)
                                  : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF00D4FF)
                                      : Colors.white
                                          .withValues(alpha: 0.1)),
                            ),
                            child: Text("$target%",
                                style: TextStyle(
                                    color: isSelected
                                        ? const Color(0xFF00D4FF)
                                        : Colors.white38,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // DEADLINE
                    const Text("Deadline",
                        style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () async {
                        DateTime now = DateTime.now();
                        DateTime last = _selectedType == "Short Term"
                            ? now.add(const Duration(days: 28))
                            : now.add(const Duration(days: 365));

                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDeadline,
                          firstDate: now,
                          lastDate: last,
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: Color(0xFF00D4FF),
                                  onPrimary: Colors.black,
                                  surface: Color(0xFF15151E),
                                  onSurface: Colors.white,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDeadline = picked);
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D4FF)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFF00D4FF)
                                  .withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "${selectedDeadline.day} ${_monthName(selectedDeadline.month)} ${selectedDeadline.year}",
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                            ),
                            const Icon(Icons.calendar_month_rounded,
                                color: Color(0xFF00D4FF), size: 20),
                          ],
                        ),
                      ),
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
                        const Color(0xFF00D4FF).withValues(alpha: 0.2),
                    side: const BorderSide(color: Color(0xFF00D4FF)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      _addGoal(
                        title: titleController.text.trim(),
                        description: descController.text.trim(),
                        category: selectedCategory,
                        deadline: selectedDeadline,
                        targetProgress: selectedTarget,
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("INITIALIZE",
                      style: TextStyle(
                          color: Color(0xFF00D4FF),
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
  // FIREBASE OPERATIONS
  // =========================================================================
  Future<void> _addGoal({
    required String title,
    required String description,
    required String category,
    required DateTime deadline,
    required int targetProgress,
  }) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection('goals').add({
      'title': title,
      'description': description,
      'category': category,
      'type': _selectedType,
      'deadline': deadline.toIso8601String(),
      'targetProgress': targetProgress,
      'currentProgress': 0,
      'isCompleted': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _updateProgress(
      String goalId, int currentProgress, int change) async {
    if (_uid == null) return;
    int newProgress = (currentProgress + change).clamp(0, 100);
    bool isCompleted = newProgress >= 100;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('goals')
        .doc(goalId)
        .update({
      'currentProgress': newProgress,
      'isCompleted': isCompleted,
    });
  }

  Future<void> _deleteGoal(String goalId) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('goals')
        .doc(goalId)
        .delete();
  }

  // =========================================================================
  // BUILD
  // =========================================================================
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
                color: Colors.amberAccent.withValues(alpha: 0.08),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
            child: Container(color: Colors.black.withValues(alpha: 0.2)),
          ),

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
                                color:
                                    Colors.white.withValues(alpha: 0.1)),
                          ),
                          child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 18),
                        ),
                      ),
                      const SizedBox(width: 15),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("MACRO VISION",
                              style: TextStyle(
                                  color: Colors.amberAccent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 4)),
                          SizedBox(height: 4),
                          Text("Goal Matrix",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),

                // TYPE TOGGLE
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF15151E).withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.05)),
                  ),
                  child: Row(
                    children: _types.map((type) {
                      bool isSelected = _selectedType == type;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedType = type),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding:
                                const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.amberAccent
                                      .withValues(alpha: 0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: isSelected
                                      ? Colors.amberAccent
                                      : Colors.transparent),
                            ),
                            child: Center(
                              child: Text(type,
                                  style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.white54,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // GOALS LIST
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                   stream: _db
                        .collection('users')
                        .doc(_uid)
                        .collection('goals')
                        .where('type', isEqualTo: _selectedType)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                            child: CircularProgressIndicator(
                                color: Colors.amberAccent));
                      }
                      if (!snapshot.hasData ||
                          snapshot.data!.docs.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.track_changes_rounded,
                                  color: Colors.white12, size: 60),
                              const SizedBox(height: 15),
                              Text(
                                "NO ${_selectedType.toUpperCase()} GOALS.\nTAP '+' TO SET YOUR VISION.",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Colors.white38,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1),
                              ),
                            ],
                          ),
                        );
                      }

                      final goals = snapshot.data!.docs;
                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(
                            left: 20, right: 20, bottom: 100),
                        itemCount: goals.length,
                        itemBuilder: (context, index) =>
                            _buildGoalCard(goals[index]),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),

      // FAB
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 20, right: 10),
        child: GestureDetector(
          onTap: _showAddGoalDialog,
          child: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [Colors.amberAccent, Color(0xFF00D4FF)]),
              boxShadow: [
                BoxShadow(
                    color: Colors.amberAccent.withValues(alpha: 0.4),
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
  // GOAL CARD
  // =========================================================================
  Widget _buildGoalCard(DocumentSnapshot doc) {
    String goalId = doc.id;
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    String title = data['title'] ?? 'Unknown Goal';
    String description = data['description'] ?? '';
    String category = data['category'] ?? 'Other';
    String deadlineStr = data['deadline'] ?? '';
    int currentProgress = data['currentProgress'] ?? 0;
    int targetProgress = data['targetProgress'] ?? 100;
    bool isCompleted = data['isCompleted'] ?? false;

    Color catColor = _categoryColors[category] ?? Colors.white54;
    IconData catIcon = _categoryIcons[category] ?? Icons.star_rounded;

    // Deadline format
    String deadlineDisplay = '';
    if (deadlineStr.isNotEmpty) {
      try {
        DateTime deadline = DateTime.parse(deadlineStr);
        int daysLeft = deadline.difference(DateTime.now()).inDays;
        deadlineDisplay = daysLeft > 0
            ? "$daysLeft days left"
            : daysLeft == 0
                ? "Due Today!"
                : "Overdue";
      } catch (e) {
        deadlineDisplay = '';
      }
    }

    double progressRatio =
        (currentProgress / targetProgress).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Dismissible(
        key: Key(goalId),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => _deleteGoal(goalId),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(20)),
          child: const Icon(Icons.delete_outline_rounded,
              color: Colors.white, size: 28),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF15151E).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isCompleted
                  ? catColor.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.05),
            ),
            boxShadow: isCompleted
                ? [
                    BoxShadow(
                        color: catColor.withValues(alpha: 0.1),
                        blurRadius: 15)
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOP ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: catColor.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(catIcon, color: catColor, size: 12),
                        const SizedBox(width: 5),
                        Text(category,
                            style: TextStyle(
                                color: catColor,
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1)),
                      ],
                    ),
                  ),

                  // Deadline
                  if (deadlineDisplay.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: deadlineDisplay.contains("Overdue")
                            ? Colors.redAccent.withValues(alpha: 0.1)
                            : deadlineDisplay.contains("Today")
                                ? Colors.orangeAccent
                                    .withValues(alpha: 0.1)
                                : Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(deadlineDisplay,
                          style: TextStyle(
                              color: deadlineDisplay.contains("Overdue")
                                  ? Colors.redAccent
                                  : deadlineDisplay.contains("Today")
                                      ? Colors.orangeAccent
                                      : Colors.white54,
                              fontSize: 9,
                              fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // TITLE
              Row(
                children: [
                  if (isCompleted)
                    const Icon(Icons.verified_rounded,
                        color: Colors.greenAccent, size: 18),
                  if (isCompleted) const SizedBox(width: 8),
                  Expanded(
                    child: Text(title,
                        style: TextStyle(
                          color: isCompleted
                              ? Colors.white54
                              : Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: Colors.white38,
                        )),
                  ),
                ],
              ),

              // DESCRIPTION
              if (description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(description,
                    style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                        height: 1.4)),
              ],
              const SizedBox(height: 15),

              // PROGRESS BAR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("PROGRESS",
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1)),
                  Text("$currentProgress / $targetProgress%",
                      style: TextStyle(
                          color: catColor,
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
                  widthFactor: progressRatio,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isCompleted ? Colors.greenAccent : catColor,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                            color: catColor.withValues(alpha: 0.5),
                            blurRadius: 6)
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // PROGRESS BUTTONS
              if (!isCompleted)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Decrease
                    GestureDetector(
                      onTap: () => _updateProgress(
                          goalId, currentProgress, -10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color:
                                  Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: const Text("-10%",
                            style: TextStyle(
                                color: Colors.white54,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Increase
                    GestureDetector(
                      onTap: () => _updateProgress(
                          goalId, currentProgress, 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: catColor.withValues(alpha: 0.3)),
                        ),
                        child: Text("+10%",
                            style: TextStyle(
                                color: catColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                )
              else
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color:
                              Colors.greenAccent.withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: Colors.greenAccent, size: 16),
                        SizedBox(width: 8),
                        Text("GOAL ACHIEVED",
                            style: TextStyle(
                                color: Colors.greenAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      "Jan", "Feb", "Mar", "Apr", "May", "Jun",
      "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ];
    return months[month - 1];
  }
}