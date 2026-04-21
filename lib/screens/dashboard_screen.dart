import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_dashboard_screen.dart';
import 'responder_dashboard_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _userRole = "User";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkRole();
  }

  Future<void> _checkRole() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userRole = prefs.getString('user_role') ?? "User";
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.red)));
    }

    // Routing to the separate dashboard based on role
    if (_userRole == "User") {
      return const UserDashboardScreen();
    } else {
      return const ResponderDashboardScreen();
    }
  }
}
