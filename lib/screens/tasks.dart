import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui';
import '../services/database_service.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  String _selectedCategory = "ALL";
  bool _aiSortingEnabled = true;
  
  final DatabaseService _dbService = DatabaseService();

  // =========================================================================
  // ➕ ACTION: ADD TASK DIALOG
  // =========================================================================
  void _showAddTaskDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController timeController = TextEditingController(text: "10:00 AM");
    String selectedCat = "Deep Work";
    bool isCritical = false;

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
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.5)
                ),
              ),
              title: const Text(
                "INITIALIZE PROTOCOL", 
                style: TextStyle(
                  color: Color(0xFF00D4FF), 
                  fontSize: 14, 
                  fontWeight: FontWeight.w900, 
                  letterSpacing: 2
                )
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Protocol Title",
                        labelStyle: const TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF00D4FF))
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: timeController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Time Setup (e.g. 02:00 PM)",
                        labelStyle: const TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))
                        ),
                        focusedBorder: const UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFF00D4FF))
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    DropdownButtonFormField<String>(
                      value: selectedCat,
                      dropdownColor: const Color(0xFF15151E),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: "Category",
                        labelStyle: const TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))
                        ),
                      ),
                      items: ["Deep Work", "Critical", "Quick", "Health", "Learning"].map((cat) {
                        return DropdownMenuItem(
                          value: cat, 
                          child: Text(cat)
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedCat = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 25),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Mark as Critical", 
                          style: TextStyle(
                            color: Colors.white, 
                            fontWeight: FontWeight.bold
                          )
                        ),
                        Switch(
                          value: isCritical,
                          onChanged: (val) {
                            setDialogState(() {
                              isCritical = val;
                            });
                          },
                          // 🔴 FIX: Using updated Switch properties to avoid warnings
                          activeTrackColor: Colors.redAccent.withValues(alpha: 0.5),
                          activeThumbColor: Colors.redAccent,
                          inactiveThumbColor: Colors.white38,
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                        ),
                      ],
                    )
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  }, 
                  child: const Text(
                    "CANCEL", 
                    style: TextStyle(color: Colors.white54)
                  )
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00D4FF).withValues(alpha: 0.2),
                    side: const BorderSide(color: Color(0xFF00D4FF)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)
                    ),
                  ),
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      // 🔴 FIX: Using Named Parameters for Backend
                      _dbService.addTask(
                        title: titleController.text.trim(),
                        time: timeController.text.trim(),
                        category: selectedCat,
                        isCritical: isCritical,
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text(
                    "EXECUTE", 
                    style: TextStyle(
                      color: Color(0xFF00D4FF), 
                      fontWeight: FontWeight.bold
                    )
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
            top: -50, 
            right: -50, 
            child: Container(
              width: 250, 
              height: 250, 
              decoration: BoxDecoration(
                shape: BoxShape.circle, 
                color: const Color(0xFF6C63FF).withValues(alpha: 0.15)
              )
            )
          ),
          Positioned(
            bottom: 100, 
            left: -100, 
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
            child: Container(
              color: Colors.black.withValues(alpha: 0.2)
            )
          ),

          // ==========================================
          // 📱 MAIN TASKS CONTENT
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
                            "ACTIVE PROTOCOLS", 
                            style: TextStyle(
                              color: Color(0xFF00D4FF), 
                              fontSize: 11, 
                              fontWeight: FontWeight.w900, 
                              letterSpacing: 4
                            )
                          ),
                          SizedBox(height: 5),
                          Text(
                            "Today's Targets", 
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
                          border: Border.all(
                            color: const Color(0xFF6C63FF).withValues(alpha: 0.3)
                          ),
                        ),
                        child: const Icon(
                          Icons.check_circle_outline_rounded, 
                          color: Color(0xFF6C63FF), 
                          size: 24
                        ),
                      )
                    ],
                  ),
                ),

                // --- AI AUTO-SORT BANNER ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF15151E).withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: _aiSortingEnabled 
                            ? const Color(0xFF00D4FF).withValues(alpha: 0.3) 
                            : Colors.white.withValues(alpha: 0.05)
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded, 
                              color: _aiSortingEnabled 
                                  ? const Color(0xFF00D4FF) 
                                  : Colors.white38, 
                              size: 18
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "AI Auto-Prioritization", 
                              style: TextStyle(
                                color: _aiSortingEnabled ? Colors.white : Colors.white54, 
                                fontSize: 13, 
                                fontWeight: FontWeight.bold
                              )
                            ),
                          ],
                        ),
                        Switch(
                          value: _aiSortingEnabled,
                          onChanged: (val) {
                            setState(() {
                              _aiSortingEnabled = val;
                            });
                          },
                          // 🔴 FIX: Using updated Switch properties
                          activeThumbColor: const Color(0xFF00D4FF),
                          activeTrackColor: const Color(0xFF00D4FF).withValues(alpha: 0.5),
                          inactiveThumbColor: Colors.white38,
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.1),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // --- CATEGORY FILTERS ---
                SizedBox(
                  height: 35,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    children: [
                      _buildFilterChip("ALL"),
                      _buildFilterChip("Critical"),
                      _buildFilterChip("Deep Work"),
                      _buildFilterChip("Quick"),
                      _buildFilterChip("Health"),
                      _buildFilterChip("Learning"),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ==========================================
                // 🔴 LIVE FIREBASE STREAM BUILDER
                // ==========================================
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: _dbService.getTasks(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: Color(0xFF00D4FF))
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
                            "NO ACTIVE PROTOCOLS.\nTAP '+' TO INITIALIZE.", 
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

                      // SAFELY PARSE DATA & FILTER
                      final tasks = snapshot.data!.docs.where(
                        (doc) {
                          Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
                          String cat = data.containsKey('category') ? data['category'] : 'Uncategorized';
                          
                          if (_selectedCategory == "ALL") {
                            return true;
                          }
                          return cat == _selectedCategory;
                        }
                      ).toList();

                      // APPLY AI SORTING SAFELY
                      if (_aiSortingEnabled) {
                        tasks.sort(
                          (a, b) {
                            Map<String, dynamic> dataA = a.data() as Map<String, dynamic>;
                            Map<String, dynamic> dataB = b.data() as Map<String, dynamic>;
                            
                            bool aDone = dataA.containsKey('isCompleted') ? dataA['isCompleted'] : false;
                            bool bDone = dataB.containsKey('isCompleted') ? dataB['isCompleted'] : false;
                            bool aCrit = dataA.containsKey('isCritical') ? dataA['isCritical'] : false;
                            bool bCrit = dataB.containsKey('isCritical') ? dataB['isCritical'] : false;

                            if (aDone != bDone) return aDone ? 1 : -1; 
                            if (aCrit != bCrit) return aCrit ? -1 : 1; 
                            return 0;
                          }
                        );
                      }

                      return ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          return _buildTaskCard(tasks[index]);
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
      // ➕ FLOATING ACTION BUTTON
      // ==========================================
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 80.0, right: 10),
        child: GestureDetector(
          onTap: _showAddTaskDialog, 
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
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.4), 
                  blurRadius: 15
                )
              ]
            ),
            child: const Icon(
              Icons.add_rounded, 
              color: Colors.white, 
              size: 30
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // 📂 HELPER: TASK CARD (WITH NAMED PARAMETERS FIX)
  // =========================================================================
  Widget _buildTaskCard(DocumentSnapshot doc) {
    String taskId = doc.id;
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    String title = data.containsKey('title') ? data['title'] : 'Unknown Protocol';
    String time = data.containsKey('time') ? data['time'] : '--:--';
    String category = data.containsKey('category') ? data['category'] : 'Uncategorized';
    bool isDone = data.containsKey('isCompleted') ? data['isCompleted'] : false;
    bool isCritical = data.containsKey('isCritical') ? data['isCritical'] : false;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Dismissible(
        key: Key(taskId),
        direction: DismissDirection.endToStart,
        onDismissed: (direction) {
          _dbService.deleteTask(taskId); 
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                "PROTOCOL DELETED", 
                style: TextStyle(
                  color: Colors.white, 
                  fontWeight: FontWeight.bold, 
                  letterSpacing: 1
                )
              ),
              backgroundColor: Colors.redAccent.shade700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.8), 
            borderRadius: BorderRadius.circular(20)
          ),
          child: const Icon(
            Icons.delete_outline_rounded, 
            color: Colors.white, 
            size: 30
          ),
        ),
        child: GestureDetector(
          onTap: () {
            // 🔴 FIX: Using Named Parameters for Backend
            _dbService.toggleTaskStatus(
              taskId: taskId, 
              currentStatus: isDone, 
              category: category,
            );
          }, 
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDone 
                  ? Colors.white.withValues(alpha: 0.02) 
                  : const Color(0xFF15151E).withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDone 
                    ? Colors.white.withValues(alpha: 0.05) 
                    : isCritical 
                        ? Colors.redAccent.withValues(alpha: 0.3) 
                        : Colors.white.withValues(alpha: 0.05)
              ),
              boxShadow: isCritical && !isDone 
                  ? [
                      BoxShadow(
                        color: Colors.redAccent.withValues(alpha: 0.1), 
                        blurRadius: 10
                      )
                    ] 
                  : [],
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 24, 
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDone ? const Color(0xFF00D4FF) : Colors.transparent,
                    border: Border.all(
                      color: isDone ? const Color(0xFF00D4FF) : Colors.white38, 
                      width: 2
                    ),
                    boxShadow: isDone 
                        ? [
                            const BoxShadow(
                              color: Color(0xFF00D4FF), 
                              blurRadius: 8
                            )
                          ] 
                        : [],
                  ),
                  child: isDone 
                      ? const Icon(Icons.check_rounded, color: Colors.black, size: 16) 
                      : null,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title, 
                        style: TextStyle(
                          color: isDone ? Colors.white38 : Colors.white, 
                          fontSize: 15, 
                          fontWeight: FontWeight.bold, 
                          decoration: isDone ? TextDecoration.lineThrough : null, 
                          decorationColor: Colors.white38
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded, 
                            color: isDone ? Colors.white24 : Colors.white54, 
                            size: 12
                          ),
                          const SizedBox(width: 4),
                          Text(
                            time, 
                            style: TextStyle(
                              color: isDone ? Colors.white24 : Colors.white54, 
                              fontSize: 11
                            )
                          ),
                          const SizedBox(width: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: isCritical && !isDone 
                                  ? Colors.redAccent.withValues(alpha: 0.1) 
                                  : const Color(0xFF6C63FF).withValues(alpha: 0.1), 
                              borderRadius: BorderRadius.circular(8)
                            ),
                            child: Text(
                              category, 
                              style: TextStyle(
                                color: isCritical && !isDone 
                                    ? Colors.redAccent 
                                    : const Color(0xFF6C63FF), 
                                fontSize: 9, 
                                fontWeight: FontWeight.bold
                              ),
                            ),
                          )
                        ],
                      )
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

  // =========================================================================
  // 🔘 HELPER: CATEGORY CHIP
  // =========================================================================
  Widget _buildFilterChip(String label) {
    bool isSelected = _selectedCategory == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? const Color(0xFF00D4FF).withValues(alpha: 0.2) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? const Color(0xFF00D4FF) 
                : Colors.white.withValues(alpha: 0.1)
          ),
          boxShadow: isSelected 
              ? [
                  const BoxShadow(
                    color: Color(0xFF00D4FF), 
                    blurRadius: 10
                  )
                ] 
              : [],
        ),
        child: Center(
          child: Text(
            label, 
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white54, 
              fontSize: 11, 
              fontWeight: FontWeight.bold, 
              letterSpacing: 1
            )
          ),
        ),
      ),
    );
  }
}