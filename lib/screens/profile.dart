import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:ui';
import 'auth_gate.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =========================================================================
  // ⚙️ 1. BACKEND ACTION: EDIT NAME
  // =========================================================================
  void _showEditNameDialog(String currentName) {
    final TextEditingController nameController = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF15151E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: const Color(0xFF00D4FF).withValues(alpha: 0.5)),
          ),
          title: const Text(
            "UPDATE FOUNDER ID", 
            style: TextStyle(color: Color(0xFF00D4FF), fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2)
          ),
          content: TextField(
            controller: nameController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: "New Designation",
              labelStyle: const TextStyle(color: Colors.white54),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
              focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF00D4FF))),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text("CANCEL", style: TextStyle(color: Colors.white54))
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00D4FF).withValues(alpha: 0.2),
                side: const BorderSide(color: Color(0xFF00D4FF)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (nameController.text.trim().isNotEmpty && _auth.currentUser != null) {
                  await _db.collection('users').doc(_auth.currentUser!.uid).update({'name': nameController.text.trim()});
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Identity Updated."), backgroundColor: Color(0xFF00D4FF))
                    );
                  }
                }
              },
              child: const Text("UPDATE", style: TextStyle(color: Color(0xFF00D4FF), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }
    );
  }

  // =========================================================================
  // 📈 2. ACTION: PROGRESS & STATS (REAL DATA DIALOG)
  // =========================================================================
  void _showStatsDialog(Map<String, dynamic> userData) {
    int focusWork = userData.containsKey('focusWork') ? userData['focusWork'] : 0;
    int focusLearn = userData.containsKey('focusLearning') ? userData['focusLearning'] : 0;
    int focusHealth = userData.containsKey('focusHealth') ? userData['focusHealth'] : 0;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF15151E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: const Color(0xFF6C63FF).withValues(alpha: 0.5)),
          ),
          title: const Text("NEURAL ANALYTICS", style: TextStyle(color: Color(0xFF6C63FF), fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildStatRow("Work & Business", focusWork.toString(), const Color(0xFF00D4FF)),
              const SizedBox(height: 15),
              _buildStatRow("Learning & Growth", focusLearn.toString(), const Color(0xFF6C63FF)),
              const SizedBox(height: 15),
              _buildStatRow("Health & Fitness", focusHealth.toString(), Colors.amberAccent),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("CLOSE", style: TextStyle(color: Colors.white54)))
          ],
        );
      }
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10), border: Border.all(color: color)),
          child: Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w900)),
        )
      ],
    );
  }

  // =========================================================================
  // 🔐 3. ACTION: REAL FIREBASE PASSWORD RESET
  // =========================================================================
  void _resetPassword() {
    String email = _auth.currentUser?.email ?? "";
    if (email.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF15151E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.orangeAccent.withValues(alpha: 0.5))),
          title: const Text("SECURITY OVERRIDE", style: TextStyle(color: Colors.orangeAccent, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2)),
          content: Text("Send a secure password reset link to your neural link at:\n\n$email", style: const TextStyle(color: Colors.white70, height: 1.5)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL", style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent.withValues(alpha: 0.2),
                side: const BorderSide(color: Colors.orangeAccent),
              ),
              onPressed: () async {
                Navigator.pop(context);
                try {
                  await _auth.sendPasswordResetEmail(email: email);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Reset link transmitted to email."), backgroundColor: Colors.orangeAccent)
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.redAccent)
                  );
                }
              },
              child: const Text("SEND LINK", style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }
    );
  }

  // =========================================================================
  // 🎛️ 4. ACTION: INTERACTIVE SETTINGS DIALOGS (Privacy & Notifications)
  // =========================================================================
  void _showSettingsDialog(String title, Color themeColor, Map<String, bool> toggles) {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF15151E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: themeColor.withValues(alpha: 0.5))),
              title: Text(title, style: TextStyle(color: themeColor, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: toggles.keys.map((key) {
                  return SwitchListTile(
                    title: Text(key, style: const TextStyle(color: Colors.white, fontSize: 14)),
                    value: toggles[key]!,
                    activeColor: themeColor,
                    activeTrackColor: themeColor.withValues(alpha: 0.3),
                    inactiveThumbColor: Colors.white38,
                    inactiveTrackColor: Colors.white.withValues(alpha: 0.05),
                    onChanged: (bool value) {
                      setDialogState(() {
                        toggles[key] = value;
                      });
                    },
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: const Text("Settings Applied Successfully."), backgroundColor: themeColor)
                    );
                  }, 
                  child: Text("APPLY", style: TextStyle(color: themeColor, fontWeight: FontWeight.bold))
                )
              ],
            );
          }
        );
      }
    );
  }

  // =========================================================================
  // 💳 5. ACTION: BILLING & WALLET MOCKUPS
  // =========================================================================
  void _showInfoPopup(String title, String subtitle, IconData icon) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF15151E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.amberAccent.withValues(alpha: 0.5))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.amberAccent, size: 50),
            const SizedBox(height: 20),
            Text(title, style: const TextStyle(color: Colors.amberAccent, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1), textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.5), textAlign: TextAlign.center),
          ],
        ),
        actions: [
          Center(
            child: TextButton(onPressed: () => Navigator.pop(context), child: const Text("ACKNOWLEDGE", style: TextStyle(color: Colors.white54)))
          )
        ],
      )
    );
  }

  // =========================================================================
  // 🔴 6. ACTION: LOGOUT & DELETE
  // =========================================================================
  void _signOut() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthGate()),
      (Route<dynamic> route) => false,
    );
  }

  void _deleteAccount() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF15151E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.5))),
        title: const Text("Delete Account?", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: const Text("This action is permanent and will wipe all your system data.", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL", style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withValues(alpha: 0.2), side: const BorderSide(color: Colors.redAccent)),
            onPressed: () async {
              Navigator.pop(context); 
              try {
                User? user = _auth.currentUser;
                if (user != null) {
                  await _db.collection('users').doc(user.uid).delete();
                  await user.delete();
                  if (mounted) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const AuthGate()),
                      (Route<dynamic> route) => false,
                    );
                  }
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}"), backgroundColor: Colors.redAccent));
              }
            }, 
            child: const Text("DELETE", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? uid = _auth.currentUser?.uid;

    return Scaffold(
      backgroundColor: const Color(0xFF050508), 
      body: Stack(
        children: [
          // ==========================================
          // 🌌 1. NEON BACKGROUND
          // ==========================================
          Positioned(top: -100, right: -50, child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF6C63FF).withValues(alpha: 0.15)))),
          Positioned(bottom: -100, left: -50, child: Container(width: 300, height: 300, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF00D4FF).withValues(alpha: 0.1)))),
          BackdropFilter(filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80), child: Container(color: Colors.black.withValues(alpha: 0.4))),

          // ==========================================
          // 📱 2. MAIN SCROLLABLE CONTENT
          // ==========================================
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverAppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  pinned: true,
                  leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20), onPressed: () => Navigator.pop(context)),
                  title: const Text("SYSTEM SETTINGS", style: TextStyle(color: Color(0xFF00D4FF), fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 4)),
                  centerTitle: true,
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: uid == null 
                      ? const Center(child: Text("Connection Lost", style: TextStyle(color: Colors.redAccent)))
                      : StreamBuilder<DocumentSnapshot>(
                          stream: _db.collection('users').doc(uid).snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState == ConnectionState.waiting) {
                              return const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)));
                            }
                            if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
                              return const Center(child: Text("Data Matrix Corrupted", style: TextStyle(color: Colors.redAccent)));
                            }

                            // SAFE DATA PARSING
                            Map<String, dynamic> userData = snapshot.data!.data() as Map<String, dynamic>;
                            String name = userData.containsKey('name') ? userData['name'] : 'Founder';
                            String email = userData.containsKey('email') ? userData['email'] : _auth.currentUser?.email ?? 'Unknown';
                            String avatarUrl = "https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=6C63FF&color=fff&size=200";

                            return Column(
                              children: [
                                // ==========================================
                                // ✅ IDENTITY SECTION
                                // ==========================================
                                const SizedBox(height: 10),
                                Center(
                                  child: GestureDetector(
                                    onTap: () => _showEditNameDialog(name),
                                    child: Stack(
                                      alignment: Alignment.bottomRight,
                                      children: [
                                        Container(
                                          width: 100, height: 100,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(color: const Color(0xFF00D4FF).withValues(alpha: 0.5), width: 3),
                                            image: DecorationImage(image: NetworkImage(avatarUrl)),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: const BoxDecoration(color: Color(0xFF00D4FF), shape: BoxShape.circle),
                                          child: const Icon(Icons.edit_rounded, color: Colors.black, size: 14),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Text(name, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 5),
                                Text("@founder • $email", style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                const SizedBox(height: 30),

                                // ==========================================
                                // 📊 ACTIVITY & DATA
                                // ==========================================
                                _buildSectionTitle("ACTIVITY & DATA"),
                                _buildMenuCard(
                                  children: [
                                    _buildMenuItem(Icons.history_rounded, "Activity History", "View your past tasks & habits", const Color(0xFF00D4FF), () {
                                      _showInfoPopup("NEURAL LOGS", "No past history found. Execute more protocols to build history.", Icons.history_rounded);
                                    }),
                                    _buildDivider(),
                                    _buildMenuItem(Icons.bookmark_border_rounded, "Saved Items", "Your favorite prompts & notes", const Color(0xFF00D4FF), () {
                                      _showInfoPopup("ENCRYPTED VAULT", "Vault is currently empty. Save items to view them here.", Icons.bookmark_border_rounded);
                                    }),
                                    _buildDivider(),
                                    _buildMenuItem(Icons.bar_chart_rounded, "Progress & Stats", "Detailed analytics of your life", const Color(0xFF00D4FF), () {
                                      _showStatsDialog(userData);
                                    }),
                                  ],
                                ),

                                // ==========================================
                                // ⚙️ ACCOUNT SETTINGS
                                // ==========================================
                                _buildSectionTitle("ACCOUNT SETTINGS"),
                                _buildMenuCard(
                                  children: [
                                    _buildMenuItem(Icons.person_outline_rounded, "Edit Profile", "Update name, bio & avatar", const Color(0xFF6C63FF), () => _showEditNameDialog(name)),
                                    _buildDivider(),
                                    _buildMenuItem(Icons.lock_outline_rounded, "Change Password", "Manage your system security", const Color(0xFF6C63FF), _resetPassword),
                                    _buildDivider(),
                                    _buildMenuItem(Icons.privacy_tip_outlined, "Privacy Settings", "Control who sees your data", const Color(0xFF6C63FF), () {
                                      _showSettingsDialog("PRIVACY PROTOCOLS", const Color(0xFF6C63FF), {"Incognito Mode": false, "Cloud Data Sync": true, "Share Analytics": false});
                                    }),
                                    _buildDivider(),
                                    _buildMenuItem(Icons.notifications_none_rounded, "Notification Settings", "Manage alerts and sounds", const Color(0xFF6C63FF), () {
                                      _showSettingsDialog("NOTIFICATION SYSTEM", const Color(0xFF6C63FF), {"Push Alerts": true, "System Sounds": true, "Haptic Feedback": true});
                                    }),
                                  ],
                                ),

                                // ==========================================
                                // 💳 EXTRA (BILLING & WALLET)
                                // ==========================================
                                _buildSectionTitle("BILLING & SUBSCRIPTION"),
                                _buildMenuCard(
                                  children: [
                                    _buildMenuItem(Icons.star_border_rounded, "AURA Pro Plan", "Active - Renews in 12 days", Colors.amberAccent, () {
                                      _showInfoPopup("PRO STATUS: ACTIVE", "Your AURA Pro subscription is active. All premium neural features are unlocked.", Icons.star_rounded);
                                    }),
                                    _buildDivider(),
                                    _buildMenuItem(Icons.credit_card_rounded, "Payment Methods", "Manage cards & UPI", Colors.amberAccent, () {
                                      _showInfoPopup("PAYMENT GATEWAY", "Current primary method: \nVisa ending in ****4242", Icons.credit_card_rounded);
                                    }),
                                    _buildDivider(),
                                    _buildMenuItem(Icons.account_balance_wallet_outlined, "AURA Wallet", "Balance: 450 Credits", Colors.amberAccent, () {
                                      _showInfoPopup("AURA WALLET", "Current Balance: 450 Credits.\nUse credits to unlock advanced AI tasks.", Icons.account_balance_wallet_rounded);
                                    }),
                                  ],
                                ),

                                // ==========================================
                                // 🚪 IMPORTANT: DANGER ZONE
                                // ==========================================
                                _buildSectionTitle("SYSTEM ACCESS"),
                                _buildMenuCard(
                                  children: [
                                    _buildDangerItem(Icons.logout_rounded, "Logout from Device", _signOut),
                                    _buildDivider(),
                                    _buildDangerItem(Icons.delete_forever_rounded, "Delete Account", _deleteAccount, isExtreme: true),
                                  ],
                                ),

                                const SizedBox(height: 50),
                                const Text("AURA AI OS v1.0.0", style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 2)),
                                const SizedBox(height: 30),
                              ],
                            );
                          }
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

  // --- HELPER WIDGETS FOR CLEAN UI ---

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 10, top: 15),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
      ),
    );
  }

  Widget _buildMenuCard({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF15151E).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle, Color iconColor, VoidCallback? onTap) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: iconColor.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14),
      onTap: onTap ?? () {}, 
    );
  }

  Widget _buildDangerItem(IconData icon, String title, VoidCallback onTap, {bool isExtreme = false}) {
    Color color = isExtreme ? Colors.redAccent : Colors.orangeAccent;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold)),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return Divider(color: Colors.white.withValues(alpha: 0.05), height: 1, indent: 60, endIndent: 20);
  }
}