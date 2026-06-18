import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../features/home/home_screen.dart';
import '../features/auth/welcome_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Firebase mendeteksi status
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        // User sudah login
        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // User belum login (tidak ada data user)
        return const WelcomeScreen();
      },
    );
  }
}
