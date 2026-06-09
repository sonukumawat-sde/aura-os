import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Apni screens ko import karna
import 'auth_screen.dart';
import '../main.dart'; // MainLifeOS (Dashboard) ke liye

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // StreamBuilder automatically Firebase se real-time updates leta hai
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        
        // 1. Jab tak Firebase check kar raha hai (Loading State)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0A0A0F),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
            ),
          );
        }

        // 2. Agar Firebase ko user mil gaya (Already Logged In)
        if (snapshot.hasData) {
          return const MainLifeOS(); // Seedha Dashboard dikhao
        }

        // 3. Agar user naya hai ya log out ho gaya hai (Not Logged In)
        return const AuthScreen(); // Login/Signup screen dikhao
      },
    );
  }
}