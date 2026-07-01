import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'maps_screen.dart';

class ResponderDashboardScreen extends StatefulWidget {
  const ResponderDashboardScreen({super.key});

  @override
  State<ResponderDashboardScreen> createState() =>
      _ResponderDashboardScreenState();
}

class _ResponderDashboardScreenState extends State<ResponderDashboardScreen> {
  int _selectedIndex = 0;
  String _userName = "Organization";
  String _userRole = "volunteer";
  String? _docId;
  bool _isOnline = true;
  bool _isVerified = false;
  bool _isLoading = true;

  int _totalBeds = 0;
  int _availableBeds = 0;
  List<String> _specializations = [];
  String _emergencyPhone = '';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  String get _collectionName => _userRole == 'hospital'
      ? 'hospitals'
      : _userRole == 'ngo'
      ? 'ngos'
      : 'volunteers';

  Future<void> _loadUserData() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return;

      for (final collection in ['hospitals', 'ngos', 'volunteers']) {
        final doc = await _db.collection(collection).doc(uid).get();
        if (doc.exists) {
          final data = doc.data()!;
          setState(() {
            _docId = uid;
            _userName = data['hospitalName'] ??
                data['ngoName'] ??
                data['fullName'] ??
                'Organization';
            _userRole = data['role'] ?? 'volunteer';
            _isOnline = data['isAvailableNow'] ?? true;
            _isVerified = data['isVerified'] ?? false;
            if (_userRole == 'hospital') {
              _totalBeds = data['totalBeds'] ?? 0;
              _availableBeds = data['availableBeds'] ?? 0;
              _specializations =
              List<String>.from(data['specializations'] ?? []);
              _emergencyPhone = data['emergencyPhone'] ?? '';
            }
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

  Future<void> _toggleOnlineStatus(bool value) async {
    if (_docId == null) return;
    setState(() => _isOnline = value);
    await _db.collection(_collectionName).doc(_docId).update({
      'isAvailableNow': value,
    });
  }

  Future<void> _updateBeds(int available) async {
    if (_docId == null) return;
    await _db.collection('hospitals').doc(_docId).update({
      'availableBeds': available,
    });
    setState(() => _availableBeds = available);
  }

  Future<void> _updateHospitalSettings(List<String> specializations,
      String emergencyPhone, int totalBeds, int availableBeds) async {
    if (_docId == null) return;

    if (availableBeds > totalBeds) availableBeds = totalBeds;
    if (availableBeds < 0) availableBeds = 0;
    if (totalBeds < 0) totalBeds = 0;

    await _db.collection('hospitals').doc(_docId).update({
      'specializations': specializations,
      'emergencyPhone': emergencyPhone,
      'totalBeds': totalBeds,
      'availableBeds': availableBeds,
    });
    setState(() {
      _specializations = specializations;
      _emergencyPhone = emergencyPhone;
      _totalBeds = totalBeds;
      _availableBeds = availableBeds;
    });
  }

  Future<void> _acceptRequest(String requestId) async {
    await _db.collection('emergencyRequests').doc(requestId).update({
      'status': 'dispatched',
      'responderId': _docId,
      'responderName': _userName,
    });
  }

  Future<void> _rejectRequest(String requestId) async {
    await _db.collection('emergencyRequests').doc(requestId).update({
      'status': 'pending',
    });
  }

  Future<void> _updateCaseStatus(String requestId, String newStatus) async {
    await _db.collection('emergencyRequests').doc(requestId).update({
      'status': newStatus,
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator(color: Colors.red)));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            if (!_isVerified) _buildVerificationBanner(),
            _buildNavigationTabs(),
            Expanded(child: _buildBodyContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    IconData roleIcon = _userRole == 'hospital'
        ? Icons.local_hospital_rounded
        : _userRole == 'ngo'
        ? Icons.groups_rounded
        : Icons.volunteer_activism_rounded;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12)),
                  child: Icon(roleIcon, color: Colors.red),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_userRole.toUpperCase(),
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.blueGrey[400],
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1)),
                      Row(
                        children: [
                          Flexible(
                            child: Text(_userName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF1E293B))),
                          ),
                          const SizedBox(width: 6),
                          if (_isVerified)
                            const Icon(Icons.verified_rounded,
                                color: Colors.blue, size: 18)
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: Colors.orange
                                      .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6)),
                              child: const Text("PENDING",
                                  style: TextStyle(
                                      fontSize: 8,
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Column(
                children: [
                  Switch(
                    value: _isOnline,
                    onChanged: _toggleOnlineStatus,
                    activeColor: Colors.green,
                  ),
                  Text(_isOnline ? "Online" : "Offline",
                      style: TextStyle(
                          fontSize: 9,
                          color: _isOnline ? Colors.green : Colors.grey,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              IconButton(
                icon:
                const Icon(Icons.person_outline, color: Colors.blueGrey),
                onPressed: () =>
                    Navigator.pushNamed(context, '/responder_profile'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_top_rounded,
              color: Colors.orange, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Your account is pending verification. Our team will review your registration details soon.",
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.orange[800],
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationTabs() {
    final tabs = _userRole == 'hospital'
        ? ["Dashboard", "Map", "Bed Status", "Requests", "My Cases", "History", "Settings"]
        : ["Dashboard", "Map", "Requests", "My Cases", "History"];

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
    final isHospital = _userRole == 'hospital';

    final views = isHospital
        ? [
      _buildMainDashboard(),
      const MapsScreen(),
      _buildBedStatusView(),
      _buildIncomingRequestsView(),
      _buildMyCasesView(),
      _buildHistoryView(),
      _buildHospitalSettingsView(),
    ]
        : [
      _buildMainDashboard(),
      const MapsScreen(),
      _buildIncomingRequestsView(),
      _buildMyCasesView(),
      _buildHistoryView(),
    ];

    if (_selectedIndex >= views.length) return views[0];
    return views[_selectedIndex];
  }

  Widget _buildMainDashboard() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          if (_userRole == 'hospital') _buildBedSummaryCard(),
          if (_userRole == 'hospital') const SizedBox(height: 20),
          _buildLiveStatsRow(),
          const SizedBox(height: 30),
          _buildSectionHeader("Incoming Requests"),
          const SizedBox(height: 15),
          _buildIncomingRequestsList(limit: 3),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildBedSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Available Beds",
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 4),
              Text("$_availableBeds / $_totalBeds",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900)),
            ],
          ),
          ElevatedButton(
            onPressed: () => setState(() => _selectedIndex = 2),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1D4ED8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: const Text("Update",
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildBedStatusView() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Update Bed Availability",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          if (_totalBeds == 0)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Total beds not set yet. Go to Settings tab to set your total bed capacity first.",
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue[800],
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0))),
            child: Column(
              children: [
                Text("$_availableBeds",
                    style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                        color: Colors.blue)),
                Text("Available out of $_totalBeds total beds",
                    style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton.filled(
                      onPressed: _availableBeds > 0
                          ? () => _updateBeds(_availableBeds - 1)
                          : null,
                      icon: const Icon(Icons.remove),
                      style: IconButton.styleFrom(
                          backgroundColor: Colors.red.withValues(alpha: 0.1),
                          foregroundColor: Colors.red),
                    ),
                    const SizedBox(width: 30),
                    IconButton.filled(
                      onPressed: _availableBeds < _totalBeds
                          ? () => _updateBeds(_availableBeds + 1)
                          : null,
                      icon: const Icon(Icons.add),
                      style: IconButton.styleFrom(
                          backgroundColor:
                          Colors.green.withValues(alpha: 0.1),
                          foregroundColor: Colors.green),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveStatsRow() {
    return StreamBuilder<QuerySnapshot>(
      stream: _db
          .collection('emergencyRequests')
          .where('status', isEqualTo: 'dispatched')
          .where('responderId', isEqualTo: _docId)
          .snapshots(),
      builder: (context, activeSnapshot) {
        int active = activeSnapshot.data?.docs.length ?? 0;
        return StreamBuilder<QuerySnapshot>(
          stream: _db
              .collection('emergencyRequests')
              .where('status', isEqualTo: 'resolved')
              .where('responderId', isEqualTo: _docId)
              .snapshots(),
          builder: (context, resolvedSnapshot) {
            int resolved = resolvedSnapshot.data?.docs.length ?? 0;
            return Row(
              children: [
                _buildStatCard("$active", "Active", Icons.bolt, Colors.red),
                _buildStatCard("$resolved", "Resolved",
                    Icons.check_circle_outline, Colors.green),
                _buildStatCard(_isOnline ? "ON" : "OFF", "Status",
                    Icons.circle, _isOnline ? Colors.green : Colors.grey),
              ],
            );
          },
        );
      },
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
            Icon(icon, size: 18, color: color),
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
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomingRequestsView() {
    return _buildIncomingRequestsList(limit: null);
  }

  Widget _buildIncomingRequestsList({int? limit}) {
    Query query = _db
        .collection('emergencyRequests')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true);

    if (limit != null) query = query.limit(limit);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.red));
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(40),
            child: Center(
              child: Column(
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 60, color: Colors.green[200]),
                  const SizedBox(height: 12),
                  const Text("No pending requests",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey)),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding:
          EdgeInsets.symmetric(horizontal: limit != null ? 0 : 20),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildRequestActionCard(doc.id, data);
          },
        );
      },
    );
  }

  Widget _buildRequestActionCard(
      String requestId, Map<String, dynamic> data) {
    final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
    final timeAgo = createdAt != null
        ? "${DateTime.now().difference(createdAt).inMinutes} min ago"
        : "Just now";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.red.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
                color: Colors.red.withValues(alpha: 0.05), blurRadius: 10)
          ]),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                      backgroundColor: Colors.red.withValues(alpha: 0.1),
                      child: const Icon(Icons.person, color: Colors.red)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['userName'] ?? 'Unknown',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(data['address'] ?? 'Location shared',
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ],
              ),
              Text(timeAgo,
                  style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 10)),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(data['type'] ?? 'Emergency',
                      style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 12))),
              const SizedBox(width: 8),
              Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                      (data['severity'] ?? 'medium')
                          .toString()
                          .toUpperCase(),
                      style: const TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                          fontSize: 11))),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                  child: ElevatedButton(
                      onPressed: () => _acceptRequest(requestId),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      child: const Text("Accept"))),
              const SizedBox(width: 12),
              Expanded(
                  child: OutlinedButton(
                      onPressed: () => _rejectRequest(requestId),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      child: const Text("Skip"))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMyCasesView() {
    return StreamBuilder<QuerySnapshot>(
      stream: _db
          .collection('emergencyRequests')
          .where('responderId', isEqualTo: _docId)
          .where('status', isEqualTo: 'dispatched')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.red));
        }
        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_shipping_outlined,
                    size: 60, color: Colors.blueGrey[100]),
                const SizedBox(height: 12),
                const Text("No active cases",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildActiveCaseCard(doc.id, data);
          },
        );
      },
    );
  }

  Widget _buildActiveCaseCard(String requestId, Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                  backgroundColor: Colors.blue.withValues(alpha: 0.1),
                  child: const Icon(Icons.person, color: Colors.blue)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data['userName'] ?? 'Unknown',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(data['type'] ?? 'Emergency',
                        style:
                        TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(data['address'] ?? 'Location shared',
              style: const TextStyle(fontSize: 13, color: Colors.black54)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _updateCaseStatus(requestId, 'en_route'),
                  icon: const Icon(Icons.directions_car, size: 16),
                  label: const Text("En Route"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: data['status'] == 'en_route'
                          ? Colors.blue
                          : Colors.blue.withValues(alpha: 0.1),
                      foregroundColor: data['status'] == 'en_route'
                          ? Colors.white
                          : Colors.blue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _updateCaseStatus(requestId, 'resolved'),
                  icon: const Icon(Icons.check_circle, size: 16),
                  label: const Text("Resolved"),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryView() {
    return StreamBuilder<QuerySnapshot>(
      stream: _db
          .collection('emergencyRequests')
          .where('responderId', isEqualTo: _docId)
          .where('status', isEqualTo: 'resolved')
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final totalResolved = docs.length;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                _buildStatCard("$totalResolved", "Total Rescues",
                    Icons.emergency_rounded, Colors.green),
                _buildStatCard("4.8", "Rating",
                    Icons.star_rounded, Colors.orange),
              ],
            ),
            const SizedBox(height: 25),
            const Text("Past Cases",
                style:
                TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 15),
            if (docs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text("No resolved cases yet",
                      style: TextStyle(color: Colors.grey[500])),
                ),
              ),
            ...docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0))),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['userName'] ?? 'Unknown',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          Text(data['type'] ?? '',
                              style: TextStyle(
                                  color: Colors.grey[500], fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildHospitalSettingsView() {
    final specController =
    TextEditingController(text: _specializations.join(', '));
    final phoneController = TextEditingController(text: _emergencyPhone);
    final totalBedsController =
    TextEditingController(text: _totalBeds.toString());
    final availableBedsController =
    TextEditingController(text: _availableBeds.toString());

    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Hospital Settings",
                style:
                TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            const Text("Total Beds",
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: totalBedsController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "e.g. 50",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),

            const Text("Currently Available Beds",
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: availableBedsController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: "e.g. 20",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 20),

            const Text("Specializations (comma separated)",
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: specController,
              decoration: InputDecoration(
                hintText: "Cardiology, Orthopedics, ICU",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            const Text("Emergency Contact Number",
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: "0124-4567891",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  final specs = specController.text
                      .split(',')
                      .map((s) => s.trim())
                      .where((s) => s.isNotEmpty)
                      .toList();

                  final total =
                      int.tryParse(totalBedsController.text) ?? 0;
                  final available =
                      int.tryParse(availableBedsController.text) ?? 0;

                  _updateHospitalSettings(specs, phoneController.text.trim(),
                      total, available);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Settings updated ✅"),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Save Settings",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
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
}