import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui';
import '../services/database_service.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  final DatabaseService _dbService = DatabaseService();

  // Color Palette for Habits (Using direct ARGB integers to avoid deprecation warnings)
  final List<int> _habitColors = [
    0xFF6C63FF, // Purple
    0xFF00D4FF, // Cyan
    0xFFFF6B6B, // Red
    0xFFFFD93D, // Yellow
    0xFF1DD1A1, // Green
  ];

  final List<IconData> _habitIcons = [
    Icons.fitness_center_rounded,
    Icons.menu_book_rounded,
    Icons.water_drop_rounded,
    Icons.self_improvement_rounded,
    Icons.code_rounded,
    Icons.directions_run_rounded,
  ];

  // =========================================================================
  // ➕ ACTION: ADD HABIT DIALOG
  // =========================================================================
  void _showAddHabitDialog() {
    final TextEditingController titleController = TextEditingController();
    int selectedColor = _habitColors[0];
    IconData selectedIcon = _habitIcons[0];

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
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.5)
                ),
              ),
              title: const Text(
                "NEW NEURAL PATHWAY", 
                style: TextStyle(
                  color: Color(0xFF6C63FF), 
                  fontSize: 14, 
                  fontWeight: FontWeight.w900, 
                  letterSpacing: 2
                )
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Habit Designation",
                        labelStyle: const TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF6C63FF))
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "Color Theme", 
                      style: TextStyle(
                        color: Colors.white54, 
                        fontSize: 12, 
                        fontWeight: FontWeight.bold
                      )
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      children: _habitColors.map((colorInt) {
                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              selectedColor = colorInt;
                            });
                          },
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
                                width: 2
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      "Protocol Icon", 
                      style: TextStyle(
                        color: Colors.white54, 
                        fontSize: 12, 
                        fontWeight: FontWeight.bold
                      )
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _habitIcons.map((icon) {
                        return GestureDetector(
                          onTap: () {
                            setDialogState(() {
                              selectedIcon = icon;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: selectedIcon == icon 
                                  ? Color(selectedColor).withValues(alpha: 0.2) 
                                  : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selectedIcon == icon 
                                    ? Color(selectedColor) 
                                    : Colors.transparent
                              )
                            ),
                            child: Icon(
                              icon, 
                              color: selectedIcon == icon ? Color(selectedColor) : Colors.white54, 
                              size: 20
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
                  child: const Text("CANCEL", style: TextStyle(color: Colors.white54))
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.2),
                    side: const BorderSide(color: Color(0xFF6C63FF)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      // 🔴 FIX: Using Named Parameters for Backend
                      _dbService.addHabit(
                        title: titleController.text.trim(),
                        colorValue: selectedColor,
                        iconCode: selectedIcon.codePoint,
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text(
                    "INITIALIZE", 
                    style: TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold)
                  ),
                ),
              ],
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          // ==========================================
          // 🌌 NEON BACKGROUND
          // ==========================================
          Positioned(
            top: 100, 
            left: -50, 
            child: Container(
              width: 250, 
              height: 250, 
              decoration: BoxDecoration(
                shape: BoxShape.circle, 
                color: const Color(0xFF6C63FF).withValues(alpha: 0.1)
              )
            )
          ),
          Positioned(
            bottom: -50, 
            right: -50, 
            child: Container(
              width: 300, 
              height: 300, 
              decoration: BoxDecoration(
                shape: BoxShape.circle, 
                color: const Color(0xFF00D4FF).withValues(alpha: 0.1)
              )
            )
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70), 
            child: Container(color: Colors.black.withValues(alpha: 0.2))
          ),

          // ==========================================
          // 📱 MAIN HABITS CONTENT
          // ==========================================
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- HEADER ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "NEURAL PATHWAYS", 
                            style: TextStyle(
                              color: Color(0xFF6C63FF), 
                              fontSize: 11, 
                              fontWeight: FontWeight.w900, 
                              letterSpacing: 4
                            )
                          ),
                          SizedBox(height: 5),
                          Text(
                            "Habit Matrix", 
                            style: TextStyle(
                              color: Colors.white, 
                              fontSize: 24, 
                              fontWeight: FontWeight.bold, 
                              letterSpacing: 1
                            )
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
                        ),
                        child: const Icon(
                          Icons.all_inclusive_rounded, 
                          color: Color(0xFF6C63FF), 
                          size: 24
                        ),
                      )
                    ],
                  ),
                ),
                
                // ==========================================
                // 🔴 LIVE FIREBASE STREAM BUILDER
                // ==========================================
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _dbService.getHabits(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Color(0xFF6C63FF))
                        );
                      }

                      if (snapshot.hasError) {
                        return const Center(
                          child: Text(
                            "System Error. Matrix Glitch.", 
                            style: TextStyle(color: Colors.redAccent)
                          )
                        );
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text(
                            "NO ACTIVE PATHWAYS.\nTAP '+' TO INITIALIZE.", 
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white38, 
                              fontSize: 12, 
                              fontWeight: FontWeight.bold, 
                              letterSpacing: 2
                            )
                          )
                        );
                      }

                      final habits = snapshot.data!.docs;

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
                        itemCount: habits.length,
                        itemBuilder: (context, index) {
                          return _buildHabitCard(habits[index]);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      
      // ==========================================
      // ➕ FLOATING ACTION BUTTON (Add Habit)
      // ==========================================
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0, right: 10),
        child: GestureDetector(
          onTap: _showAddHabitDialog, 
          child: Container(
            width: 55, 
            height: 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle, 
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF00D4FF)]
              ), 
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.4), 
                  blurRadius: 15
                )
              ]
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // 📂 HELPER: HABIT CARD (WITH FIXES)
  // =========================================================================
  Widget _buildHabitCard(DocumentSnapshot doc) {
    String habitId = doc.id;
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    // Safe Data Extraction
    String title = data.containsKey('title') ? data['title'] : 'Unknown Protocol';
    int streak = data.containsKey('streak') ? data['streak'] : 0;
    bool isDoneToday = data.containsKey('isDoneToday') ? data['isDoneToday'] : false;
    int colorInt = data.containsKey('color') ? data['color'] : 0xFF6C63FF;
    int iconCode = data.containsKey('icon') ? data['icon'] : Icons.star.codePoint;
    List<dynamic> weekData = data.containsKey('weekData') 
        ? data['weekData'] 
        : [false, false, false, false, false, false, false];

    Color themeColor = Color(colorInt);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Dismissible(
        key: Key(habitId),
        direction: DismissDirection.endToStart,
        onDismissed: (direction) {
          _dbService.deleteHabit(habitId);
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.8), 
            borderRadius: BorderRadius.circular(25)
          ),
          child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 30),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF15151E).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: isDoneToday 
                  ? themeColor.withValues(alpha: 0.3) 
                  : Colors.white.withValues(alpha: 0.05)
            ),
            boxShadow: isDoneToday 
                ? [
                    BoxShadow(
                      color: themeColor.withValues(alpha: 0.1), 
                      blurRadius: 20
                    )
                  ] 
                : [],
          ),
          child: Column(
            children: [
              // TOP ROW: Title and Streak
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: themeColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          IconData(iconCode, fontFamily: 'MaterialIcons'), 
                          color: themeColor, 
                          size: 24
                        ),
                      ),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title, 
                            style: const TextStyle(
                              color: Colors.white, 
                              fontSize: 16, 
                              fontWeight: FontWeight.bold
                            )
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.local_fire_department_rounded, 
                                color: streak > 0 ? Colors.orangeAccent : Colors.white38, 
                                size: 14
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "$streak Streak", 
                                style: TextStyle(
                                  color: streak > 0 ? Colors.orangeAccent : Colors.white38, 
                                  fontSize: 12, 
                                  fontWeight: FontWeight.bold
                                )
                              )
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                  
                  // 🔴 FIX: Using Named Parameters for the DO IT button
                  GestureDetector(
                    onTap: () {
                      _dbService.toggleHabitAction(
                        habitId: habitId, 
                        currentStatus: isDoneToday, 
                        currentStreak: streak, 
                        currentWeekData: weekData,
                      );
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        color: isDoneToday 
                            ? themeColor.withValues(alpha: 0.2) 
                            : Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: isDoneToday ? themeColor : Colors.transparent
                        ),
                      ),
                      child: Text(
                        isDoneToday ? "SYNCED" : "DO IT", 
                        style: TextStyle(
                          color: isDoneToday ? themeColor : Colors.white, 
                          fontSize: 12, 
                          fontWeight: FontWeight.w900, 
                          letterSpacing: 1
                        )
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 20),
              
              // BOTTOM ROW: 7-Day Matrix
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  bool isDayDone = false;
                  if (i < weekData.length) {
                    isDayDone = weekData[i] == true;
                  }
                  return Container(
                    width: 35, 
                    height: 8,
                    decoration: BoxDecoration(
                      color: isDayDone ? themeColor : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: isDayDone 
                          ? [
                              BoxShadow(
                                color: themeColor.withValues(alpha: 0.5), 
                                blurRadius: 5
                              )
                            ] 
                          : [],
                    ),
                  );
                }),
              )
            ],
          ),
        ),
      ),
    );
  }
}