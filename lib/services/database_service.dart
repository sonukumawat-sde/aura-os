import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'api_keys.dart';

// ✅ FIX — google_generative_ai SDK India mein block hai
//          Ab direct Gemini REST API use ho rahi hai via http package
//          pubspec.yaml mein add karo: http: ^1.2.0
//          aur REMOVE karo: google_generative_ai

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? get _uid => _auth.currentUser?.uid;

  // =========================================================================
  // GEMINI REST HELPER — SDK ki jagah direct HTTP call
  // =========================================================================
  static const String _geminiUrl =
      'https://generativelanguage.googleapis.com/v1/models/gemini-pro:generateContent';

  Future<String?> _callGemini(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse('$_geminiUrl?key=${ApiKeys.geminiKey}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": prompt}
              ]
            }
          ],
          "generationConfig": {
            "maxOutputTokens": 300,
            "temperature": 0.7,
          }
        }),
      );

      // ✅ Debug — status aur response terminal mein dikhega
      debugPrint("Gemini status: ${response.statusCode}");
      if (response.statusCode != 200) {
        debugPrint("Gemini error body: ${response.body}");
        return null;
      }

      final jsonBody = jsonDecode(response.body);
      final text = jsonBody['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
      debugPrint("Gemini response: $text");
      return text;
    } catch (e) {
      debugPrint("Gemini exception: $e");
      return null;
    }
  }

  // =========================================================================
  // FOUNDER PROFILE
  // =========================================================================
  Stream<DocumentSnapshot> getFounderProfile() {
    if (_uid == null) return const Stream.empty();
    final DocumentReference docRef = _db.collection('users').doc(_uid);
    docRef.get().then((DocumentSnapshot doc) {
      if (!doc.exists) {
        docRef.set({
          'uid': _uid,
          'name': 'Founder',
          'email': _auth.currentUser?.email ?? 'Unknown',
          'level': 1,
          'xp': 0,
          'lifeScore': 85.0,
          'joinedAt': FieldValue.serverTimestamp(),
          'heatmapData': List.generate(35, (index) => 0),
          'focusWork': 0,
          'focusLearning': 0,
          'focusHealth': 0,
          'aiInsight': "System Ready. Execute protocols to begin tracking.",
        });
      }
    });
    return docRef.snapshots();
  }

  // =========================================================================
  // AI DAILY INSIGHT
  // =========================================================================
  Future<void> generateAIInsight() async {
    if (_uid == null) return;

    try {
      final DocumentSnapshot userDoc =
          await _db.collection('users').doc(_uid).get();
      if (!userDoc.exists) return;

      final Map<String, dynamic> data =
          userDoc.data() as Map<String, dynamic>;

      int level = data.containsKey('level') ? data['level'] : 1;
      int xp = data.containsKey('xp') ? data['xp'] : 0;
      double lifeScore = data.containsKey('lifeScore')
          ? (data['lifeScore'] as num).toDouble()
          : 85.0;
      int focusWork =
          data.containsKey('focusWork') ? data['focusWork'] : 0;
      int focusLearning =
          data.containsKey('focusLearning') ? data['focusLearning'] : 0;
      int focusHealth =
          data.containsKey('focusHealth') ? data['focusHealth'] : 0;

      final QuerySnapshot tasksSnap = await _db
          .collection('users')
          .doc(_uid)
          .collection('tasks')
          .get();
      int totalTasks = tasksSnap.docs.length;
      int completedTasks = tasksSnap.docs.where((doc) {
        final d = doc.data() as Map<String, dynamic>;
        return d.containsKey('isCompleted') && d['isCompleted'] == true;
      }).length;

      final QuerySnapshot habitsSnap = await _db
          .collection('users')
          .doc(_uid)
          .collection('habits')
          .get();
      int totalHabits = habitsSnap.docs.length;
      int completedHabits = habitsSnap.docs.where((doc) {
        final d = doc.data() as Map<String, dynamic>;
        return d.containsKey('isDoneToday') && d['isDoneToday'] == true;
      }).length;

      final String prompt =
          'You are AURA, an elite AI life coach for a high-performance founder. '
          'Analyze this data and give a powerful personalized daily insight in 2-3 sentences. '
          'Be direct, motivating, and specific. Use a futuristic confident tone. '
          'METRICS: Life Score: ${lifeScore.toStringAsFixed(1)}/100, '
          'Level: $level, XP: $xp, '
          'Tasks: $completedTasks done out of $totalTasks, '
          'Habits: $completedHabits done out of $totalHabits, '
          'Focus: Work=$focusWork Learning=$focusLearning Health=$focusHealth. '
          'Give ONLY the insight text. No greetings, no labels. Max 60 words.';

      // ✅ SDK ki jagah direct REST call
      final String? insight = await _callGemini(prompt);

      await _db.collection('users').doc(_uid).update({
        'aiInsight': insight?.trim() ??
            "System analyzing your patterns. Keep executing protocols.",
      });
    } catch (e) {
      await _db.collection('users').doc(_uid).update({
        'aiInsight':
            "Neural analysis pending. Complete more protocols for deeper insights.",
      });
    }
  }

  // =========================================================================
  // CORE AUTOMATION ENGINE
  // =========================================================================
  Future<void> _updateSystemMetrics({
    required int xpChange,
    required double scoreChange,
    required String category,
    required bool isAdding,
  }) async {
    if (_uid == null) return;
    final DocumentReference docRef = _db.collection('users').doc(_uid);

    await _db.runTransaction((Transaction transaction) async {
      final DocumentSnapshot snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;
      final Map<String, dynamic> data =
          snapshot.data() as Map<String, dynamic>;

      int currentXp = data.containsKey('xp') ? data['xp'] : 0;
      double currentScore = data.containsKey('lifeScore')
          ? (data['lifeScore'] as num).toDouble()
          : 85.0;
      int level = data.containsKey('level') ? data['level'] : 1;
      int focusWork =
          data.containsKey('focusWork') ? data['focusWork'] : 0;
      int focusLearning =
          data.containsKey('focusLearning') ? data['focusLearning'] : 0;
      int focusHealth =
          data.containsKey('focusHealth') ? data['focusHealth'] : 0;

      if (isAdding) {
        if (category == "Deep Work" ||
            category == "Critical" ||
            category == "Quick" ||
            category == "WORK & BIZ") {
          focusWork += 1;
        } else if (category == "Learning" || category == "LEARNING") {
          focusLearning += 1;
        } else if (category == "Health" || category == "HEALTH") {
          focusHealth += 1;
        }
      } else {
        if (category == "Deep Work" ||
            category == "Critical" ||
            category == "Quick" ||
            category == "WORK & BIZ") {
          focusWork = focusWork > 0 ? focusWork - 1 : 0;
        } else if (category == "Learning" || category == "LEARNING") {
          focusLearning = focusLearning > 0 ? focusLearning - 1 : 0;
        } else if (category == "Health" || category == "HEALTH") {
          focusHealth = focusHealth > 0 ? focusHealth - 1 : 0;
        }
      }

      int newXp = currentXp + xpChange;
      if (newXp < 0) newXp = 0;
      int newLevel = level;
      if (newXp >= (level * 1000)) newLevel += 1;

      double newScore = currentScore + scoreChange;
      if (newScore > 100.0) newScore = 100.0;
      if (newScore < 0.0) newScore = 0.0;

      List<dynamic> heatmap = data.containsKey('heatmapData')
          ? List.from(data['heatmapData'])
          : List.generate(35, (index) => 0);
      int currentHeat = heatmap[34];
      if (isAdding && currentHeat < 4) {
        heatmap[34] = currentHeat + 1;
      } else if (!isAdding && currentHeat > 0) {
        heatmap[34] = currentHeat - 1;
      }

      transaction.update(docRef, {
        'xp': newXp,
        'level': newLevel,
        'lifeScore': newScore,
        'focusWork': focusWork,
        'focusLearning': focusLearning,
        'focusHealth': focusHealth,
        'heatmapData': heatmap,
      });
    });

    generateAIInsight();
  }

  // =========================================================================
  // TASKS
  // =========================================================================
  Future<void> addTask({
    required String title,
    required String time,
    required String category,
    required bool isCritical,
  }) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection('tasks').add({
      'title': title,
      'time': time,
      'category': category,
      'isCompleted': false,
      'isCritical': isCritical,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getTasks() {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('tasks')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> toggleTaskStatus({
    required String taskId,
    required bool currentStatus,
    required String category,
  }) async {
    if (_uid == null) return;
    bool newStatus = !currentStatus;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('tasks')
        .doc(taskId)
        .update({'isCompleted': newStatus});
    await _updateSystemMetrics(
      xpChange: newStatus ? 50 : -50,
      scoreChange: newStatus ? 0.2 : -0.2,
      category: category,
      isAdding: newStatus,
    );
  }

  Future<void> deleteTask(String taskId) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('tasks')
        .doc(taskId)
        .delete();
  }

  // =========================================================================
  // HABITS
  // =========================================================================
  Future<void> addHabit({
    required String title,
    required int colorValue,
    required int iconCode,
  }) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection('habits').add({
      'title': title,
      'streak': 0,
      'isDoneToday': false,
      'color': colorValue,
      'icon': iconCode,
      'weekData': [false, false, false, false, false, false, false],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getHabits() {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('habits')
        .snapshots();
  }

  Future<void> toggleHabitAction({
    required String habitId,
    required bool currentStatus,
    required int currentStreak,
    required List<dynamic> currentWeekData,
  }) async {
    if (_uid == null) return;
    bool newStatus = !currentStatus;
    int newStreak = newStatus
        ? currentStreak + 1
        : (currentStreak > 0 ? currentStreak - 1 : 0);
    List<dynamic> updatedWeekData = List.from(currentWeekData);
    updatedWeekData[6] = newStatus;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('habits')
        .doc(habitId)
        .update({
      'isDoneToday': newStatus,
      'streak': newStreak,
      'weekData': updatedWeekData,
    });
    await _updateSystemMetrics(
      xpChange: newStatus ? 20 : -20,
      scoreChange: newStatus ? 0.1 : -0.1,
      category: "Health",
      isAdding: newStatus,
    );
  }

  Future<void> deleteHabit(String habitId) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('habits')
        .doc(habitId)
        .delete();
  }

  // =========================================================================
  // PLANS
  // =========================================================================
  Future<void> addPlan({
    required String type,
    required String title,
    required String deadline,
    required int colorValue,
    required List<Map<String, dynamic>> subPlans,
  }) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection('plans').add({
      'type': type,
      'title': title,
      'deadline': deadline,
      'status': 'Pending',
      'color': colorValue,
      'isExpanded': false,
      'subPlans': subPlans,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getPlans(String type) {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('plans')
        .where('type', isEqualTo: type)
        .snapshots();
  }

  Future<void> togglePlanSubTask({
    required String planId,
    required List<dynamic> subPlans,
    required int subTaskIndex,
  }) async {
    if (_uid == null) return;
    subPlans[subTaskIndex]['isDone'] = !subPlans[subTaskIndex]['isDone'];
    int doneCount =
        subPlans.where((sub) => sub['isDone'] == true).length;
    double progress =
        subPlans.isNotEmpty ? doneCount / subPlans.length : 0.0;
    String newStatus = "Pending";
    if (progress == 1.0) {
      newStatus = "Achieved";
    } else if (progress > 0) {
      newStatus = "In Progress";
    }
    await _db
        .collection('users')
        .doc(_uid)
        .collection('plans')
        .doc(planId)
        .update({'subPlans': subPlans, 'status': newStatus});
    bool isDoneNow = subPlans[subTaskIndex]['isDone'];
    await _updateSystemMetrics(
      xpChange: isDoneNow ? 100 : -100,
      scoreChange: isDoneNow ? 0.5 : -0.5,
      category: "Deep Work",
      isAdding: isDoneNow,
    );
  }

  Future<void> deletePlan(String planId) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('plans')
        .doc(planId)
        .delete();
  }

  Future<void> saveAIBreakdown({
    required String planId,
    required List<Map<String, dynamic>> aiGeneratedSubPlans,
  }) async {
    if (_uid == null) return;
    await _db
        .collection('users')
        .doc(_uid)
        .collection('plans')
        .doc(planId)
        .update({
      'subPlans': aiGeneratedSubPlans,
      'isExpanded': true,
      'status': 'In Progress',
    });
  }

  Future<void> addManualSubPlan({
    required String planId,
    required List<dynamic> currentSubPlans,
    required String subPlanTitle,
  }) async {
    if (_uid == null) return;
    List<dynamic> updatedSubPlans = List.from(currentSubPlans);
    updatedSubPlans.add({"title": subPlanTitle, "isDone": false});
    int doneCount =
        updatedSubPlans.where((sub) => sub['isDone'] == true).length;
    double progress = updatedSubPlans.isNotEmpty
        ? doneCount / updatedSubPlans.length
        : 0.0;
    String newStatus = "Pending";
    if (progress == 1.0) {
      newStatus = "Achieved";
    } else if (progress > 0) {
      newStatus = "In Progress";
    }
    await _db
        .collection('users')
        .doc(_uid)
        .collection('plans')
        .doc(planId)
        .update({
      'subPlans': updatedSubPlans,
      'status': newStatus,
      'isExpanded': true,
    });
  }

  // =========================================================================
  // AI PLAN BREAKDOWN
  // =========================================================================
  Future<List<Map<String, dynamic>>> generateAIPlanBreakdown({
    required String planTitle,
    required String deadline,
    required String planType,
  }) async {
    try {
      final String prompt =
          'You are AURA, an elite AI life coach. '
          'The user has set a specific goal. Create a PRECISE breakdown ONLY for this exact goal. '
          'GOAL: "$planTitle" '
          'DEADLINE: $deadline '
          'TYPE: $planType '
          'STRICT RULES: '
          '1. Every step must be DIRECTLY about "$planTitle" — nothing else. '
          '2. If goal is gym/fitness/workout — give gym steps only. '
          '3. If goal is business/startup — give business steps only. '
          '4. If goal is learning/course — give learning steps only. '
          '5. Be specific, practical, and actionable. '
          '6. Return ONLY 5 numbered steps. No intro, no explanation. '
          'Format: 1. Step\n2. Step\n3. Step\n4. Step\n5. Step';

      // ✅ SDK ki jagah direct REST call
      final String? responseText = await _callGemini(prompt);

      if (responseText == null || responseText.isEmpty) {
        return _fallbackSubPlans(planTitle);
      }

      List<Map<String, dynamic>> subPlans = [];
      List<String> lines = responseText
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .toList();

      for (String line in lines) {
        String cleaned =
            line.replaceAll(RegExp(r'^\d+\.\s*'), '').trim();
        if (cleaned.isNotEmpty) {
          subPlans.add({"title": cleaned, "isDone": false});
        }
      }

      if (subPlans.isEmpty) {
        return _fallbackSubPlans(planTitle);
      }
      return subPlans;
    } catch (e) {
      return _fallbackSubPlans(planTitle);
    }
  }

  List<Map<String, dynamic>> _fallbackSubPlans(String planTitle) {
    return [
      {
        "title": "Research and gather resources for $planTitle",
        "isDone": false
      },
      {"title": "Create initial structure and outline", "isDone": false},
      {"title": "Execute core implementation", "isDone": false},
      {"title": "Review, test and optimize", "isDone": false},
      {"title": "Final polish and completion", "isDone": false},
    ];
  }
}