import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic> _userData = {};
  String _role = 'user';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final db = FirebaseFirestore.instance;
      for (final collection in ['users', 'hospitals', 'ngos', 'volunteers']) {
        final doc = await db.collection(collection).doc(uid).get();
        if (doc.exists) {
          setState(() {
            _userData = doc.data() ?? {};
            _role = _userData['role'] ?? 'user';
            _isLoading = false;
          });
          return;
        }
      }
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  String _getDisplayName() {
    return _userData['fullName'] ??
        _userData['hospitalName'] ??
        _userData['ngoName'] ??
        _userData['name'] ??
        'User';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("My Profile",
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: Colors.red))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.red, width: 2),
                    ),
                    child: const CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person_rounded,
                          size: 60, color: Colors.red),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _getDisplayName(),
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B)),
                  ),
                  Text(
                    _role.toUpperCase(),
                    style: TextStyle(
                        color: Colors.red[400],
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _buildSectionHeader("Account Details"),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  if (_userData['email'] != null)
                    _buildInfoTile("Email", _userData['email']),
                  if (_userData['phone'] != null)
                    _buildInfoTile("Phone", _userData['phone']),
                  if (_userData['bloodGroup'] != null &&
                      _userData['bloodGroup'] != '')
                    _buildInfoTile(
                        "Blood Group", _userData['bloodGroup']),
                  if (_userData['address'] != null)
                    _buildInfoTile(
                        "City",
                        _userData['address']['city'] ?? ''),
                  if (_userData['address'] != null)
                    _buildInfoTile(
                        "State",
                        _userData['address']['state'] ?? ''),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (mounted) {
                    Navigator.pushNamedAndRemoveUntil(
                        context, '/login', (route) => false);
                  }
                },
                icon: const Icon(Icons.logout_rounded,
                    color: Colors.red),
                label: const Text("Logout",
                    style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(title,
          style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF64748B))),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Column(
      children: [
        Padding(
          padding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500)),
              Text(value,
                  style: const TextStyle(
                      color: Color(0xFF1E293B),
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const Divider(height: 1, indent: 20, endIndent: 20),
      ],
    );
  }
}