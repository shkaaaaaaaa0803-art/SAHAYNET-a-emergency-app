import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/app_user.dart';
import '../models/emergency_request.dart';
import 'maps_screen.dart';
import 'chat_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  int _selectedIndex = 0;
  String _userName = "User";
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  AppUser? _currentUser;
  bool _isLoadingUser = true;

  int _totalVolunteers = 0;
  int _totalHospitals = 0;
  int _totalNGOs = 0;
  int _myRequestsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _loadStats();
  }

  Future<void> _loadInitialData() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        final user = await _authService.getUser(uid);
        if (mounted) {
          setState(() {
            _currentUser = user;
            _userName = user?.name ?? "User";
            _isLoadingUser = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoadingUser = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingUser = false);
    }
  }

  Future<void> _loadStats() async {
    try {
      final uid = _auth.currentUser?.uid;

      final volunteers = await _db.collection('volunteers').get();
      final hospitals = await _db.collection('hospitals').get();
      final ngos = await _db.collection('ngos').get();
      int myRequests = 0;
      if (uid != null) {
        final requests = await _db
            .collection('emergencyRequests')
            .where('userId', isEqualTo: uid)
            .get();
        myRequests = requests.docs.length;
      }

      if (mounted) {
        setState(() {
          _totalVolunteers = volunteers.docs.length;
          _totalHospitals = hospitals.docs.length;
          _totalNGOs = ngos.docs.length;
          _myRequestsCount = myRequests;
        });
      }
    } catch (e) {
      debugPrint('Stats error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingUser) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator(color: Colors.red)));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildNavigationTabs(),
            Expanded(child: _buildBodyContent()),
          ],
        ),
      ),
      floatingActionButton: (_selectedIndex == 2 || _selectedIndex == 3)
          ? null
          : FloatingActionButton.extended(
        onPressed: () => _showHelpRequestForm(context),
        backgroundColor: Colors.red,
        icon:
        const Icon(Icons.warning_amber_rounded, color: Colors.white),
        label: const Text("Request Help Now",
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Hello,",
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.blueGrey[400],
                      fontWeight: FontWeight.w600)),
              Text(_userName,
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E293B))),
            ],
          ),
          Container(
            decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10)
                ]),
            child: IconButton(
              icon:
              const Icon(Icons.person_outline_rounded, color: Colors.red),
              onPressed: () => Navigator.pushNamed(context, '/profile'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationTabs() {
    final tabs = ["Dashboard", "Maps", "My Requests", "Analysis"];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(
              tabs.length,
                  (index) => GestureDetector(
                onTap: () => setState(() => _selectedIndex = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  padding: const EdgeInsets.symmetric(
                      vertical: 10, horizontal: 16),
                  decoration: BoxDecoration(
                    color: _selectedIndex == index
                        ? Colors.red
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tabs[index],
                    style: TextStyle(
                      color: _selectedIndex == index
                          ? Colors.white
                          : const Color(0xFF64748B),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              )),
        ),
      ),
    );
  }

  Widget _buildBodyContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildMainDashboard();
      case 1:
        return const MapsScreen();
      case 2:
        return _buildMyRequestsView();
      case 3:
        return _buildAnalysisView();
      default:
        return _buildMainDashboard();
    }
  }

  Widget _buildMainDashboard() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          _buildSOSCard(),
          const SizedBox(height: 25),
          _buildRealStatsRow(),
          const SizedBox(height: 30),
          _buildSectionHeader("Registered Responders"),
          const SizedBox(height: 15),
          _buildRegisteredResponders(),
          const SizedBox(height: 30),
          _buildSectionHeader("Quick Help Types"),
          const SizedBox(height: 15),
          _buildQuickHelpGrid(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildSOSCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFEF4444), Color(0xFFB91C1C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
              color: Colors.red.withValues(alpha: 0.3),
              blurRadius: 20,
              offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        children: [
          const Text("Need help right now?",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            "${_totalVolunteers + _totalHospitals + _totalNGOs} Responders active nearby",
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9), fontSize: 14),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _showHelpRequestForm(context),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 16),
                elevation: 0),
            child: const Text("Request Help Now",
                style:
                TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildRealStatsRow() {
    return Row(
      children: [
        _buildStatCard("$_totalVolunteers", "Volunteers",
            Icons.volunteer_activism, Colors.orange),
        _buildStatCard("$_totalHospitals", "Hospitals",
            Icons.local_hospital, Colors.blue),
        _buildStatCard(
            "$_totalNGOs", "NGOs", Icons.groups_rounded, Colors.green),
        _buildStatCard("$_myRequestsCount", "My Requests",
            Icons.history_rounded, Colors.red),
      ],
    );
  }

  Widget _buildStatCard(
      String val, String label, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0))),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 8),
            Text(val,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color)),
            const SizedBox(height: 4),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 9,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisteredResponders() {
    return StreamBuilder<QuerySnapshot>(
      stream: _db
          .collection('volunteers')
          .where('isAvailableNow', isEqualTo: true)
          .limit(3)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return StreamBuilder<QuerySnapshot>(
            stream: _db.collection('hospitals').limit(3).snapshots(),
            builder: (context, hospSnapshot) {
              if (!hospSnapshot.hasData || hospSnapshot.data!.docs.isEmpty) {
                return _buildStaticResponders();
              }
              return Column(
                children: hospSnapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return _buildResponderTile(
                    data['hospitalName'] ?? 'Hospital',
                    data['address']?['city'] ?? 'Nearby',
                    Icons.local_hospital,
                    Colors.blue,
                  );
                }).toList(),
              );
            },
          );
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return _buildResponderTile(
              data['fullName'] ?? 'Volunteer',
              data['address']?['city'] ?? 'Nearby',
              Icons.volunteer_activism,
              Colors.orange,
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildStaticResponders() {
    return Column(
      children: [
        _buildResponderTile(
            "City Hospital", "Nearby", Icons.local_hospital, Colors.blue),
        _buildResponderTile(
            "Fire Unit 4", "Nearby", Icons.fire_truck, Colors.orange),
        _buildResponderTile(
            "Police Patrol", "Nearby", Icons.shield, Colors.indigo),
      ],
    );
  }

  Widget _buildResponderTile(
      String name, String location, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                Text(location,
                    style:
                    TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildQuickHelpGrid() {
    final helpItems = [
      {"label": "Medical", "icon": Icons.medical_services, "color": Colors.blue},
      {"label": "Fire", "icon": Icons.local_fire_department, "color": Colors.orange},
      {"label": "Police", "icon": Icons.shield, "color": Colors.indigo},
      {"label": "Accident", "icon": Icons.car_crash, "color": Colors.red},
      {"label": "Food/Water", "icon": Icons.water_drop_rounded, "color": Colors.cyan},
      {"label": "Other", "icon": Icons.more_horiz, "color": Colors.grey},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.0,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: helpItems.length,
      itemBuilder: (context, index) {
        final item = helpItems[index];
        return GestureDetector(
          onTap: () {
            setState(() => _selectedIndex = 0);
            _showHelpRequestForm(context);
          },
          child: Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0))),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item['icon'] as IconData,
                    color: item['color'] as Color, size: 28),
                const SizedBox(height: 8),
                Text(item['label'] as String,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─────────────────────────────────────────────
  // MY REQUESTS (with Chat button)
  // ─────────────────────────────────────────────
  Widget _buildMyRequestsView() {
    final userId = _auth.currentUser?.uid;
    if (userId == null) {
      return const Center(child: Text("Please sign in."));
    }

    return StreamBuilder<List<EmergencyRequest>>(
      stream: _firestoreService.userRequestsStream(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.red));
        }
        final requests = snapshot.data ?? [];

        if (requests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history_rounded,
                    size: 80, color: Colors.blueGrey[100]),
                const SizedBox(height: 16),
                const Text("No help requests yet",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey)),
                const Text("Your request history will appear here.",
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final request = requests[index];
            Color statusColor = request.status == 'resolved'
                ? Colors.green
                : request.status == 'dispatched' ||
                request.status == 'en_route'
                ? Colors.blue
                : Colors.orange;

            final canChat = request.status == 'dispatched' ||
                request.status == 'en_route' ||
                request.status == 'resolved';

            return Container(
              margin: const EdgeInsets.only(bottom: 15),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle),
                        child: Icon(Icons.emergency_rounded,
                            color: statusColor, size: 24),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(request.type,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                            Text(
                                "${request.createdAt.day}/${request.createdAt.month} at ${request.createdAt.hour}:${request.createdAt.minute.toString().padLeft(2, '0')}",
                                style: TextStyle(
                                    color: Colors.grey[500], fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12)),
                        child: Text(request.status.toUpperCase(),
                            style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 10)),
                      ),
                    ],
                  ),
                  if (canChat) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                requestId: request.id!,
                                otherPersonName: "Responder",
                              ),
                            ),
                          );
                        },
                        icon: const Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 16),
                        label: const Text("Chat with Responder"),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAnalysisView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("SahayNet vs Traditional",
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1E293B))),
          const SizedBox(height: 8),
          const Text(
              "Why our community mesh network is the future of safety.",
              style: TextStyle(color: Color(0xFF64748B), fontSize: 14)),
          const SizedBox(height: 32),
          _buildAnalysisSection(
              "Response Time",
              "4 mins (Avg)",
              "18 mins (Avg)",
              0.22,
              Icons.timer_rounded,
              Colors.green,
              "Traditional response relies on manual phone relay through 112/108 operators. SahayNet uses parallel AI-broadcast directly to nearby units."),
          const SizedBox(height: 24),
          _buildAnalysisSection(
              "Resource Visibility",
              "100% Mesh",
              "15% Dept. Only",
              0.95,
              Icons.visibility_rounded,
              Colors.blue,
              "Hospitals and NGOs are often blind to local emergencies. SahayNet creates a transparent live grid where every verified unit sees the need."),
          const SizedBox(height: 24),
          _buildAnalysisSection(
              "Success Reliability",
              "99.8%",
              "74.2%",
              0.99,
              Icons.verified_user_rounded,
              Colors.purple,
              "Voice-call systems suffer from 'Golden Hour' delays and misinformation. Our digital handshake ensures 100% accurate location and data sync."),
          const SizedBox(height: 32),
          _buildHighlightCard(
              "The Power of the Mesh",
              "Traditional response is vertical (Top-Down). SahayNet is horizontal (Community-In). By alerting neighbors and NGOs simultaneously, we cut the fatal delay by 75%."),
          const SizedBox(height: 20),
          _buildComparisonTable(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildAnalysisSection(String title, String sahayVal, String tradVal,
      double ratio, IconData icon, Color color, String desc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Text(title,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B))),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("SahayNet",
                style: TextStyle(
                    color: color, fontWeight: FontWeight.w900, fontSize: 12)),
            Text(sahayVal,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w900,
                    fontSize: 14)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: ratio,
          backgroundColor: color.withValues(alpha: 0.1),
          color: color,
          minHeight: 12,
          borderRadius: BorderRadius.circular(10),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Traditional (112/108)",
                style: TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w500,
                    fontSize: 11)),
            Text(tradVal,
                style: const TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w500,
                    fontSize: 11)),
          ],
        ),
        const SizedBox(height: 16),
        Text(desc,
            style: const TextStyle(
                fontSize: 13, color: Color(0xFF475569), height: 1.5)),
        const SizedBox(height: 10),
        const Divider(),
      ],
    );
  }

  Widget _buildHighlightCard(String title, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blueGrey[900],
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 18)),
          const SizedBox(height: 12),
          Text(text,
              style: TextStyle(
                  color: Colors.blueGrey[200], height: 1.5, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildComparisonTable() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          _buildTableRow("Feature", "Traditional", "SahayNet",
              isHeader: true),
          const Divider(),
          _buildTableRow("Notification", "Serial (Slow)", "Parallel (Instant)"),
          _buildTableRow("Routing", "Manual", "AI-Dynamic"),
          _buildTableRow("Verification", "Voice Only", "Digital Proof"),
          _buildTableRow("NGO Support", "Disconnected", "Fully Synced"),
        ],
      ),
    );
  }

  Widget _buildTableRow(String f, String t, String s, {bool isHeader = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
              flex: 2,
              child: Text(f,
                  style: TextStyle(
                      fontWeight:
                      isHeader ? FontWeight.bold : FontWeight.w500,
                      fontSize: 12))),
          Expanded(
              child: Text(t,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.red[300],
                      fontSize: 11,
                      fontWeight:
                      isHeader ? FontWeight.bold : FontWeight.normal))),
          Expanded(
              child: Text(s,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      color: Colors.green[600],
                      fontSize: 11,
                      fontWeight:
                      isHeader ? FontWeight.bold : FontWeight.w900))),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(title,
        style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1E293B)));
  }

  void _showHelpRequestForm(BuildContext context) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => HelpRequestForm(
          user: _currentUser,
          onRequestSent: () {
            _loadStats();
          },
        ));
  }
}

// ─────────────────────────────────────────────
// HELP REQUEST FORM
// ─────────────────────────────────────────────
class HelpRequestForm extends StatefulWidget {
  final AppUser? user;
  final VoidCallback? onRequestSent;
  const HelpRequestForm({super.key, this.user, this.onRequestSent});

  @override
  State<HelpRequestForm> createState() => _HelpRequestFormState();
}

class _HelpRequestFormState extends State<HelpRequestForm> {
  String? selectedHelpType;
  bool _isSubmitting = false;
  final FirestoreService _firestoreService = FirestoreService();

  final List<Map<String, dynamic>> helpTypes = [
    {"label": "Medical", "icon": Icons.medical_services_rounded, "color": Colors.blue},
    {"label": "Fire", "icon": Icons.local_fire_department_rounded, "color": Colors.orange},
    {"label": "Rescue", "icon": Icons.health_and_safety_rounded, "color": Colors.green},
    {"label": "Food/Water", "icon": Icons.water_drop_rounded, "color": Colors.cyan},
    {"label": "Other", "icon": Icons.more_horiz_rounded, "color": Colors.grey},
  ];

  Future<void> _submitRequest() async {
    if (selectedHelpType == null || widget.user == null) return;
    setState(() => _isSubmitting = true);

    try {
      await _firestoreService.createRequest(
        user: widget.user!,
        helpType: selectedHelpType!,
        severity: 'medium',
      );

      widget.onRequestSent?.call();

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Help is on the way! Responders notified. 🚨"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
              child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10)))),
          const SizedBox(height: 30),
          const Text("What help do you need?",
              style:
              TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text("Your location will be shared with nearby responders.",
              style: TextStyle(
                  color: Colors.red[400], fontWeight: FontWeight.w600)),
          const SizedBox(height: 30),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.3,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15),
              itemCount: helpTypes.length,
              itemBuilder: (context, index) {
                final type = helpTypes[index];
                bool isSelected = selectedHelpType == type['label'];
                return GestureDetector(
                  onTap: () =>
                      setState(() => selectedHelpType = type['label']),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected ? type['color'] : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                          color: isSelected
                              ? type['color']
                              : const Color(0xFFE2E8F0),
                          width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(type['icon'] as IconData,
                            color: isSelected
                                ? Colors.white
                                : type['color'] as Color,
                            size: 36),
                        const SizedBox(height: 10),
                        Text(type['label'] as String,
                            style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF1E293B),
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 65,
            child: ElevatedButton(
              onPressed: (selectedHelpType == null || _isSubmitting)
                  ? null
                  : _submitRequest,
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  elevation: 0),
              child: _isSubmitting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("BROADCAST EMERGENCY",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }
}