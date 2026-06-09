import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  DateTime _currentMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  final List<String> _weekDays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  final List<String> _months = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
  ];

  // =========================================================================
  // ADD EVENT DIALOG
  // =========================================================================
  void _showAddEventDialog() {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController noteController = TextEditingController();
    String selectedType = "Event";
    TimeOfDay selectedTime = TimeOfDay.now();

    final List<Map<String, dynamic>> eventTypes = [
      {"type": "Event", "icon": Icons.event_rounded, "color": const Color(0xFF00D4FF)},
      {"type": "Task", "icon": Icons.check_circle_outline_rounded, "color": const Color(0xFF6C63FF)},
      {"type": "Goal", "icon": Icons.track_changes_rounded, "color": Colors.amberAccent},
      {"type": "Reminder", "icon": Icons.notifications_rounded, "color": Colors.orangeAccent},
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
                side: BorderSide(color: const Color(0xFF00D4FF).withValues(alpha: 0.5)),
              ),
              title: Row(
                children: [
                  const Icon(Icons.add_circle_outline_rounded, color: Color(0xFF00D4FF), size: 20),
                  const SizedBox(width: 10),
                  Text(
                    "${_selectedDate.day} ${_months[_selectedDate.month - 1]}",
                    style: const TextStyle(color: Color(0xFF00D4FF), fontSize: 14,
                        fontWeight: FontWeight.w900, letterSpacing: 1),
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
                        labelText: "Title",
                        labelStyle: const TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
                        focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF00D4FF))),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // NOTE
                    TextField(
                      controller: noteController,
                      style: const TextStyle(color: Colors.white),
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: "Note (optional)",
                        labelStyle: const TextStyle(color: Colors.white54),
                        enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
                        focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF00D4FF))),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // TYPE
                    const Text("Type", style: TextStyle(color: Colors.white54,
                        fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8, runSpacing: 8,
                      children: eventTypes.map((et) {
                        bool isSelected = selectedType == et['type'];
                        Color color = et['color'] as Color;
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedType = et['type']),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: isSelected ? color.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: isSelected ? color : Colors.white.withValues(alpha: 0.1)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(et['icon'] as IconData, color: isSelected ? color : Colors.white38, size: 14),
                                const SizedBox(width: 5),
                                Text(et['type'] as String,
                                    style: TextStyle(
                                        color: isSelected ? color : Colors.white38,
                                        fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // TIME
                    const Text("Time", style: TextStyle(color: Colors.white54,
                        fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData.dark().copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: Color(0xFF00D4FF),
                                  onPrimary: Colors.black,
                                  surface: Color(0xFF15151E),
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setDialogState(() => selectedTime = picked);
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D4FF).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF00D4FF).withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(selectedTime.format(context),
                                style: const TextStyle(color: Colors.white,
                                    fontSize: 14, fontWeight: FontWeight.bold)),
                            const Icon(Icons.access_time_rounded,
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
                  child: const Text("CANCEL", style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00D4FF).withValues(alpha: 0.2),
                    side: const BorderSide(color: Color(0xFF00D4FF)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      _addEvent(
                        title: titleController.text.trim(),
                        note: noteController.text.trim(),
                        type: selectedType,
                        time: "${selectedTime.hour}:${selectedTime.minute.toString().padLeft(2, '0')}",
                        date: _selectedDate,
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text("ADD", style: TextStyle(
                      color: Color(0xFF00D4FF), fontWeight: FontWeight.bold)),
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
  Future<void> _addEvent({
    required String title,
    required String note,
    required String type,
    required String time,
    required DateTime date,
  }) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection('events').add({
      'title': title,
      'note': note,
      'type': type,
      'time': time,
      'date': "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _deleteEvent(String eventId) async {
    if (_uid == null) return;
    await _db.collection('users').doc(_uid).collection('events').doc(eventId).delete();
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
            child: Container(width: 300, height: 300,
              decoration: BoxDecoration(shape: BoxShape.circle,
                  color: const Color(0xFF6C63FF).withValues(alpha: 0.15))),
          ),
          Positioned(
            bottom: 200, right: -100,
            child: Container(width: 350, height: 350,
              decoration: BoxDecoration(shape: BoxShape.circle,
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.1))),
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
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 15),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("TIME MATRIX", style: TextStyle(
                              color: Color(0xFF00D4FF), fontSize: 11,
                              fontWeight: FontWeight.w900, letterSpacing: 4)),
                          SizedBox(height: 4),
                          Text("Calendar", style: TextStyle(
                              color: Colors.white, fontSize: 20,
                              fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),

                // CALENDAR
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildCalendar(),
                ),
                const SizedBox(height: 20),

                // SELECTED DATE EVENTS
                Expanded(
                  child: _buildEventsForDate(),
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
          onTap: _showAddEventDialog,
          child: Container(
            width: 55, height: 55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF00D4FF)]),
              boxShadow: [BoxShadow(
                  color: const Color(0xFF00D4FF).withValues(alpha: 0.4),
                  blurRadius: 15)],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // CALENDAR WIDGET
  // =========================================================================
  Widget _buildCalendar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF15151E).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
                }),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chevron_left_rounded, color: Colors.white54, size: 20),
                ),
              ),
              Text(
                "${_months[_currentMonth.month - 1]} ${_currentMonth.year}",
                style: const TextStyle(color: Colors.white, fontSize: 16,
                    fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
              GestureDetector(
                onTap: () => setState(() {
                  _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
                }),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Weekday headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _weekDays.map((day) {
              return SizedBox(
                width: 36,
                child: Center(
                  child: Text(day,
                      style: const TextStyle(color: Colors.white38,
                          fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),

          // Calendar days with event dots from Firebase
          StreamBuilder<QuerySnapshot>(
            stream: _db.collection('users').doc(_uid).collection('events').snapshots(),
            builder: (context, snapshot) {
              Set<String> eventDates = {};
              if (snapshot.hasData) {
                for (var doc in snapshot.data!.docs) {
                  final data = doc.data() as Map<String, dynamic>;
                  if (data.containsKey('date')) {
                    eventDates.add(data['date']);
                  }
                }
              }
              return _buildDaysGrid(eventDates);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDaysGrid(Set<String> eventDates) {
    DateTime firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    int startWeekday = firstDay.weekday - 1; // 0 = Monday
    int daysInMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    DateTime today = DateTime.now();

    List<Widget> dayWidgets = [];

    // Empty cells before first day
    for (int i = 0; i < startWeekday; i++) {
      dayWidgets.add(const SizedBox(width: 36, height: 36));
    }

    // Day cells
    for (int day = 1; day <= daysInMonth; day++) {
      DateTime date = DateTime(_currentMonth.year, _currentMonth.month, day);
      bool isToday = date.year == today.year &&
          date.month == today.month &&
          date.day == today.day;
      bool isSelected = date.year == _selectedDate.year &&
          date.month == _selectedDate.month &&
          date.day == _selectedDate.day;
      String dateKey =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      bool hasEvent = eventDates.contains(dateKey);

      dayWidgets.add(
        GestureDetector(
          onTap: () => setState(() => _selectedDate = date),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF00D4FF).withValues(alpha: 0.3)
                  : isToday
                      ? const Color(0xFF6C63FF).withValues(alpha: 0.2)
                      : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF00D4FF)
                    : isToday
                        ? const Color(0xFF6C63FF)
                        : Colors.transparent,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  "$day",
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : isToday
                            ? const Color(0xFF6C63FF)
                            : Colors.white70,
                    fontSize: 13,
                    fontWeight: isSelected || isToday
                        ? FontWeight.w900
                        : FontWeight.normal,
                  ),
                ),
                if (hasEvent)
                  Positioned(
                    bottom: 3,
                    child: Container(
                      width: 4, height: 4,
                      decoration: const BoxDecoration(
                        color: Color(0xFF00D4FF),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 7,
      childAspectRatio: 1,
      children: dayWidgets,
    );
  }

  // =========================================================================
  // EVENTS FOR SELECTED DATE
  // =========================================================================
  Widget _buildEventsForDate() {
    String dateKey =
        "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              const Icon(Icons.schedule_rounded, color: Color(0xFF00D4FF), size: 16),
              const SizedBox(width: 8),
              Text(
                "${_selectedDate.day} ${_months[_selectedDate.month - 1]} ${_selectedDate.year}",
                style: const TextStyle(color: Colors.white54, fontSize: 11,
                    fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _db
                .collection('users')
                .doc(_uid)
                .collection('events')
                .where('date', isEqualTo: dateKey)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00D4FF)));
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_available_rounded,
                          color: Colors.white12, size: 50),
                      const SizedBox(height: 10),
                      const Text("No events this day.\nTap '+' to add one.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white38, fontSize: 12)),
                    ],
                  ),
                );
              }

              final events = snapshot.data!.docs;
              return ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
                itemCount: events.length,
                itemBuilder: (context, index) => _buildEventCard(events[index]),
              );
            },
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // EVENT CARD
  // =========================================================================
  Widget _buildEventCard(DocumentSnapshot doc) {
    String eventId = doc.id;
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    String title = data['title'] ?? '';
    String note = data['note'] ?? '';
    String type = data['type'] ?? 'Event';
    String time = data['time'] ?? '';

    final Map<String, Color> typeColors = {
      "Event": const Color(0xFF00D4FF),
      "Task": const Color(0xFF6C63FF),
      "Goal": Colors.amberAccent,
      "Reminder": Colors.orangeAccent,
    };
    final Map<String, IconData> typeIcons = {
      "Event": Icons.event_rounded,
      "Task": Icons.check_circle_outline_rounded,
      "Goal": Icons.track_changes_rounded,
      "Reminder": Icons.notifications_rounded,
    };

    Color color = typeColors[type] ?? const Color(0xFF00D4FF);
    IconData icon = typeIcons[type] ?? Icons.event_rounded;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: Key(eventId),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => _deleteEvent(eventId),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.delete_outline_rounded,
              color: Colors.white, size: 26),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF15151E).withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.05), blurRadius: 10)
            ],
          ),
          child: Row(
            children: [
              // Time + color bar
              Column(
                children: [
                  Container(
                    width: 4, height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [BoxShadow(
                          color: color.withValues(alpha: 0.5), blurRadius: 6)],
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(color: Colors.white,
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    if (note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(note,
                          style: const TextStyle(color: Colors.white54, fontSize: 11)),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded, color: color, size: 12),
                        const SizedBox(width: 4),
                        Text(time,
                            style: TextStyle(color: color, fontSize: 11,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(type,
                              style: TextStyle(color: color, fontSize: 9,
                                  fontWeight: FontWeight.w900)),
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
    );
  }
}