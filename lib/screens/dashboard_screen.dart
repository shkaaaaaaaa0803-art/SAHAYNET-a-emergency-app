import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_dashboard_screen.dart';
import 'responder_dashboard_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _userRole = "user";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  Future<void> _checkRole() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (uid == null) {
        // Not logged in — go to login
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
              context, '/login', (route) => false);
        }
        return;
      }

      final db = FirebaseFirestore.instance;

      // Check which collection this user belongs to
      for (final collection in ['users', 'hospitals', 'ngos', 'volunteers']) {
        final doc = await db.collection(collection).doc(uid).get();
        if (doc.exists) {
          setState(() {
            _userRole = doc['role'] ?? 'user';
            _isLoading = false;
          });
          return;
        }
      }

      // User not found in any collection
      setState(() {
        _userRole = 'user';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Colors.red),
        ),
      );
    }

    // Role ke hisaab se dashboard show karo
    switch (_userRole) {
      case 'hospital':
      case 'ngo':
      case 'volunteer':
        return const ResponderDashboardScreen();
      case 'user':
      default:
        return const UserDashboardScreen();
    }
  }
}