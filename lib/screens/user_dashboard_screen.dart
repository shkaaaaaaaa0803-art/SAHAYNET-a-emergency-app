import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'maps_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  int _selectedIndex = 0;
  String _userName = "User";
  String _analysisCategory = "Overview";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('display_name') ?? "User";
    });
  }

  @override
  Widget build(BuildContext context) {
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
      floatingActionButton: _selectedIndex == 3 ? null : FloatingActionButton.extended(
        onPressed: () => _showHelpRequestForm(context),
        backgroundColor: Colors.red,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        label: const Text("Request Help Now", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
              Text("Hello,", style: TextStyle(fontSize: 14, color: Colors.blueGrey[400], fontWeight: FontWeight.w600)),
              Text(_userName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
            ],
          ),
          Container(
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: IconButton(
              icon: const Icon(Icons.person_outline_rounded, color: Colors.red),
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
          children: List.generate(tabs.length, (index) => GestureDetector(
            onTap: () => setState(() {
              _selectedIndex = index;
              if (index == 3) _analysisCategory = "Overview";
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 5),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              decoration: BoxDecoration(
                color: _selectedIndex == index ? Colors.red : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  color: _selectedIndex == index ? Colors.white : const Color(0xFF64748B),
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
      case 0: return _buildMainDashboard();
      //case 1: return const MapsScreen();
      case 2: return const Center(child: Text("User Request History"));
      case 3: return _buildAnalysisView();
      default: return _buildMainDashboard();
    }
  }

  Widget _buildMainDashboard() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSOSEmergencyCard(),
          const SizedBox(height: 25),
          _buildStatsRow(),
          const SizedBox(height: 30),
          _buildSectionHeader("Nearby Responders"),
          const SizedBox(height: 15),
          _buildNearbyResponders(),
          const SizedBox(height: 30),
          _buildSectionHeaderTitle("Quick Help Types"),
          const SizedBox(height: 15),
          _buildQuickHelpGrid(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildSOSEmergencyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFEF4444), Color(0xFFB91C1C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          const Text("Need help right now?", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.radar_rounded, color: Colors.greenAccent, size: 18),
            const SizedBox(width: 8),
            Text("8 Responders active nearby", style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14, fontWeight: FontWeight.w500))
          ]),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => _showHelpRequestForm(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16), elevation: 0),
            child: const Text("Request Help Now", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatCardSimple("14", "Responders", Icons.people_outline),
        _buildStatCardSimple("4.2m", "Avg Time", Icons.timer_outlined),
        _buildStatCardSimple("24/7", "Coverage", Icons.verified_user_outlined),
        _buildStatCardSimple("3", "My Requests", Icons.history_rounded),
      ],
    );
  }

  Widget _buildStatCardSimple(String val, String label, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE2E8F0))),
        child: Column(
          children: [
            Icon(icon, size: 20, color: Colors.blueGrey),
            const SizedBox(height: 8),
            Text(val, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Colors.blueGrey[400], fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbyResponders() {
    return Column(
      children: [
        _buildResponderTile("City Hospital (Ambulance)", "0.8 km", "3 mins", Colors.blue),
        _buildResponderTile("Sector 4 Police Unit", "1.2 km", "5 mins", Colors.indigo),
        _buildResponderTile("Central Fire Station", "2.5 km", "8 mins", Colors.orange),
      ],
    );
  }

  Widget _buildResponderTile(String name, String distance, String eta, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Row(children: [
        Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle), child: Icon(Icons.location_on_rounded, color: color, size: 20)),
        const SizedBox(width: 15),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)), Text("$distance away • ETA: $eta", style: TextStyle(color: Colors.grey[600], fontSize: 12))])),
        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey)
      ]),
    );
  }

  Widget _buildQuickHelpGrid() {
    final helpItems = [
      {"label": "Medical", "icon": Icons.medical_services, "time": "2-4m", "color": Colors.blue},
      {"label": "Fire", "icon": Icons.local_fire_department, "time": "5-8m", "color": Colors.orange},
      {"label": "Police", "icon": Icons.shield, "time": "3-5m", "color": Colors.indigo},
      {"label": "Accident", "icon": Icons.car_crash, "time": "4-6m", "color": Colors.red},
      {"label": "Roadside", "icon": Icons.handyman, "time": "10-15m", "color": Colors.green},
      {"label": "Other", "icon": Icons.more_horiz, "time": "Varies", "color": Colors.grey},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: helpItems.length,
      itemBuilder: (context, index) {
        final item = helpItems[index];
        return Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(item['icon'] as IconData, color: item['color'] as Color, size: 28),
            const SizedBox(height: 8),
            Text(item['label'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 4),
            Text(item['time'] as String, style: TextStyle(color: Colors.red[400], fontSize: 11, fontWeight: FontWeight.bold))
          ]),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
          TextButton(onPressed: () {}, child: const Text("See All", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildSectionHeaderTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
    );
  }

  // --- ANALYSIS VIEW (NEW ARCHITECTURE) ---
  Widget _buildAnalysisView() {
    return Column(
      children: [
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            children: [
              _buildAnalysisChip("Overview"),
              _buildAnalysisChip("Medical"),
              _buildAnalysisChip("Fire"),
              _buildAnalysisChip("NGO Sync"),
              _buildAnalysisChip("Architecture"),
              _buildAnalysisChip("Reliability"),
              _buildAnalysisChip("Social Impact"),
              _buildAnalysisChip("Future Tech"),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: _buildAnalysisContent(),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisChip(String label) {
    bool isSelected = _analysisCategory == label;
    return GestureDetector(
      onTap: () => setState(() => _analysisCategory = label),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: isSelected ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF64748B),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildAnalysisContent() {
    switch (_analysisCategory) {
      case "Medical": return _buildMedicalAnalysis();
      case "Fire": return _buildFireAnalysis();
      case "NGO Sync": return _buildNGOSyncAnalysis();
      case "Architecture": return _buildArchAnalysis();
      case "Reliability": return _buildReliabilityAnalysis();
      case "Social Impact": return _buildSocialImpactAnalysis();
      case "Future Tech": return _buildFutureTechAnalysis();
      default: return _buildOverviewAnalysis();
    }
  }

  Widget _buildOverviewAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatHeader("Comparative Impact", "System Overview"),
        _buildStatGraph("Response Latency", "SahayNet", "4.2m", "Govt (112)", "18.5m", 0.22, Colors.green),
        _buildStatGraph("Coordination Efficiency", "SahayNet", "98%", "Traditional", "41%", 0.98, Colors.blue),
        _buildComparisonCard("The Bottleneck Crisis", "Traditional systems use 'Serial Relay' models. SahayNet uses 'Parallel AI Broadcast', reducing notification overhead by 75%."),
        const SizedBox(height: 25),
        _buildInfoGrid([
          {"icon": Icons.bolt, "title": "75% Faster", "text": "Signal reaching unit"},
          {"icon": Icons.groups, "title": "100x Responders", "text": "Civic Mesh Network"},
          {"icon": Icons.security, "title": "Encrypted", "text": "End-to-End Safety"},
          {"icon": Icons.analytics, "title": "Real-time", "text": "Live Operations"},
        ]),
        const SizedBox(height: 25),
        _buildProblemAlert("Call Drops", "Traditional lines experience a 12% fail rate during mass emergencies. SahayNet handles 50,000+ simultaneous signals."),
        _buildLongText("Massive Scale", "Unlike traditional switchboards that scale linearly with human operators, SahayNet scales horizontally using serverless clusters, allowing it to manage city-wide disasters without a single operator being overwhelmed."),
      ],
    );
  }

  Widget _buildMedicalAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatHeader("Trauma Management", "Medical Sync"),
        _buildStatGraph("Hospital Alert Time", "SahayNet", "Instant", "Traditional", "12m Avg", 0.05, Colors.blue),
        _buildStatGraph("Bed Inventory Accuracy", "SahayNet", "Live API", "Govt 108", "Manual Call", 0.95, Colors.blue),
        _buildComparisonCard("Golden Hour Preservation", "SahayNet pre-books ICU beds based on live patient telemetry before the ambulance even reaches your home."),
        const SizedBox(height: 25),
        _buildInfoGrid([
          {"icon": Icons.local_hospital, "title": "API Driven", "text": "Bed Inventory"},
          {"icon": Icons.monitor_heart, "title": "Pre-vitals", "text": "Sent to ER"},
          {"icon": Icons.medication, "title": "Blood Bank", "text": "Stock Sync"},
          {"icon": Icons.medical_information, "title": "User Card", "text": "History Vault"},
        ]),
        const SizedBox(height: 25),
        _buildProblemAlert("The Hospital Blindspot", "108 operators have no direct visibility into private sector bed counts. SahayNet bridges the private-public healthcare gap."),
        _buildLongText("Intelligent Routing", "Our algorithm doesn't just find the nearest hospital; it finds the nearest hospital with the *specific* equipment needed for your trauma type (e.g., Burn Units, Cardiac Labs), saving precious transition time."),
      ],
    );
  }

  Widget _buildFireAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatHeader("Rapid Suppression", "Fire Mesh"),
        _buildStatGraph("First Responder Strike", "SahayNet", "2.1m", "Govt (101)", "14.8m", 0.15, Colors.orange),
        _buildStatGraph("Community Help Rate", "SahayNet", "88%", "Traditional", "2%", 0.88, Colors.orange),
        _buildComparisonCard("The First 120 Seconds", "A fire doubles in size every minute. SahayNet alerts every neighbor with an extinguisher before the fire truck even leaves the station."),
        const SizedBox(height: 25),
        _buildInfoGrid([
          {"icon": Icons.fire_extinguisher, "title": "Extinguisher", "text": "Local Mesh"},
          {"icon": Icons.water_drop, "title": "Hydrant Map", "text": "Live GIS Data"},
          {"icon": Icons.warning, "title": "Wind Flow", "text": "Predictive Path"},
          {"icon": Icons.map, "title": "Blockage", "text": "Lane Clearing"},
        ]),
        const SizedBox(height: 25),
        _buildProblemAlert("Traffic Choke", "Fire trucks are useless in narrow alleys. Our citizen mesh stops the spread at the source."),
        _buildLongText("Mesh Mitigation", "By identifying 'Fire Sentinels' (vetted shopkeepers with safety gear), SahayNet creates a human shield around an incident, preventing a kitchen fire from becoming a block fire."),
      ],
    );
  }

  Widget _buildNGOSyncAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatHeader("NGO Bridge", "Resource Gap"),
        _buildStatGraph("NGO Alert Success", "SahayNet", "100%", "Govt (112)", "0.5%", 1.0, Colors.purple),
        _buildStatGraph("Logistics Speed", "SahayNet", "High", "Govt", "Stagnant", 0.82, Colors.purple),
        _buildComparisonCard("The Invisible Army", "Local NGOs are ready but Govt 112 NEVER notifies them. SahayNet reaches every NGO within 5km in seconds."),
        const SizedBox(height: 25),
        _buildInfoGrid([
          {"icon": Icons.volunteer_activism, "title": "Direct Push", "text": "To NGO Units"},
          {"icon": Icons.inventory, "title": "Aid Stock", "text": "Visible Vault"},
          {"icon": Icons.handshake, "title": "Verified", "text": "Trusted Units"},
          {"icon": Icons.celebration, "title": "Impact", "text": "Proof of Work"},
        ]),
        const SizedBox(height: 25),
        _buildProblemAlert("Resource Wastage", "NGO aid rots in warehouses while Govt units are overwhelmed. We match supply to demand in real-time."),
        _buildLongText("Coordinated Relief", "SahayNet allows multiple NGOs to see what others are providing, preventing duplication (e.g., 5 NGOs sending food but none sending water to the same disaster zone)."),
      ],
    );
  }

  Widget _buildArchAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatHeader("Technical Core", "Architecture"),
        _buildStatGraph("Unit Pathing", "SahayNet", "Direct", "Govt Flow", "4-Stop Relay", 0.2, Colors.indigo),
        _buildStatGraph("Fault Tolerance", "SahayNet", "99.99%", "Monolithic", "60%", 0.99, Colors.indigo),
        _buildComparisonCard("Decentralized Dispatch", "Govt dispatch is centralized—if the server is down, help is gone. SahayNet uses a distributed mesh rerouting signal locally."),
        const SizedBox(height: 25),
        _buildInfoGrid([
          {"icon": Icons.cloud_sync, "title": "Self-healing", "text": "Node Recovery"},
          {"icon": Icons.gps_fixed, "title": "Raw GIS", "text": "Sub-meter Accuracy"},
          {"icon": Icons.speed, "title": "Edge AI", "text": "Low Latency"},
          {"icon": Icons.satellite_alt, "title": "Caching", "text": "Offline SOS"},
        ]),
        const SizedBox(height: 25),
        _buildLongText("Micro-Services", "Each emergency type runs on its own independent logic micro-service. This means a surge in 'Food Requests' can never slow down 'Medical SOS' processing."),
      ],
    );
  }

  Widget _buildReliabilityAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatHeader("System Integrity", "Reliability"),
        _buildStatGraph("Signal Loss Rate", "SahayNet", "0.01%", "Govt Calls", "14.2%", 0.05, Colors.pink),
        _buildStatGraph("Verification", "Digital", "Auto", "Traditional", "Manual", 0.9, Colors.pink),
        _buildComparisonCard("Anti-Prank Protocol", "SahayNet uses device-fingerprinting to stop prank calls that normally waste 40% of 112 operator time."),
        const SizedBox(height: 25),
        _buildInfoGrid([
          {"icon": Icons.history_edu, "title": "Logs", "text": "Immutable Evidence"},
          {"icon": Icons.check_circle, "title": "Vetted", "text": "Responder Identity"},
          {"icon": Icons.lock, "title": "Privacy", "text": "Zero-knowledge"},
          {"icon": Icons.update, "title": "Updates", "text": "Daily OTA fixes"},
        ]),
        const SizedBox(height: 25),
        _buildProblemAlert("Manual Verification", "In traditional systems, operators waste 3-5 minutes just verifying if a call is 'real'. We use bio-metrics and device trust-scores."),
      ],
    );
  }

  Widget _buildSocialImpactAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatHeader("Community Value", "Social Impact"),
        _buildStatGraph("Survival Rate Inc", "SahayNet", "+35%", "Traditional", "Base", 0.85, Colors.teal),
        _buildStatGraph("Citizen Trust", "SahayNet", "High", "Legacy Sys", "Low", 0.9, Colors.teal),
        _buildComparisonCard("Democratizing Safety", "SahayNet turns every phone into a life-saving terminal, removing the 'helpless bystander' effect from our streets."),
        const SizedBox(height: 25),
        _buildInfoGrid([
          {"icon": Icons.auto_graph, "title": "Lives Saved", "text": "Projected +5k/yr"},
          {"icon": Icons.family_restroom, "title": "Safety Net", "text": "Family Alerts"},
          {"icon": Icons.eco, "title": "Green Flow", "text": "Reduced Idling"},
          {"icon": Icons.diversity_3, "title": "Inclusive", "text": "Multi-lingual"},
        ]),
      ],
    );
  }

  Widget _buildFutureTechAnalysis() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatHeader("Next Generation", "Future Tech"),
        _buildComparisonCard("Drone Integration", "Version 2.0 will automatically deploy AED-carrying drones to cardiac-arrest sites identified by SahayNet GPS data."),
        const SizedBox(height: 15),
        _buildComparisonCard("Wearable Sync", "Syncing with smartwatches to detect falls or high-stress heart rates and auto-triggering an SOS when you can't."),
        const SizedBox(height: 25),
        _buildProblemAlert("Legacy Stagnation", "Govt 112/108 software hasn't seen a core architectural update in over 12 years. We update weekly."),
      ],
    );
  }

  // --- REUSABLE ANALYTICS COMPONENTS ---

  Widget _buildStatHeader(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.blueGrey[400], fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        ],
      ),
    );
  }

  Widget _buildStatGraph(String title, String label1, String val1, String label2, String val2, double ratio, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label1, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13)),
            Text(val1, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 16)),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: ratio, backgroundColor: color.withOpacity(0.1), color: color, minHeight: 12, borderRadius: BorderRadius.circular(10)),
          const SizedBox(height: 15),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label2, style: const TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w600, fontSize: 12)),
            Text(val2, style: const TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w600, fontSize: 12)),
          ]),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: 0.9, backgroundColor: const Color(0xFFF1F5F9), color: const Color(0xFFCBD5E1), minHeight: 8, borderRadius: BorderRadius.circular(10)),
        ],
      ),
    );
  }

  Widget _buildComparisonCard(String title, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1E293B), Color(0xFF0F172A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.psychology_alt_rounded, color: Colors.blueAccent, size: 24),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.white)),
          ]),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(color: Color(0xFF94A3B8), height: 1.6, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildProblemAlert(String title, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.red.withOpacity(0.05), border: Border.all(color: Colors.red.withOpacity(0.1)), borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 20), const SizedBox(width: 8), Text(title, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w900, fontSize: 16))]),
          const SizedBox(height: 10),
          Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildLongText(String title, String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 30, top: 10),
      padding: const EdgeInsets.all(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
          const SizedBox(height: 10),
          Text(text, style: const TextStyle(color: Color(0xFF64748B), height: 1.6, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildInfoGrid(List<Map<String, dynamic>> items) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.1,
      children: items.map((item) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFE2E8F0)), borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          Icon(item['icon'], color: const Color(0xFF64748B), size: 20),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(item['title'], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: Color(0xFF1E293B))),
            Text(item['text'], style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8), fontWeight: FontWeight.bold)),
          ])),
        ]),
      )).toList(),
    );
  }

  // --- REST OF DASHBOARD (Section Header, Navigation Tabs, etc.) ---

  Widget buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
          TextButton(onPressed: () {}, child: const Text("See All", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  void _showHelpRequestForm(BuildContext context) {
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.transparent, builder: (context) => const HelpRequestForm());
  }
}

class HelpRequestForm extends StatefulWidget {
  const HelpRequestForm({super.key});

  @override
  State<HelpRequestForm> createState() => _HelpRequestFormState();
}

class _HelpRequestFormState extends State<HelpRequestForm> {
  String? selectedHelpType;
  final List<Map<String, dynamic>> helpTypes = [
    {"label": "Medical", "icon": Icons.medical_services_rounded, "color": Colors.blue},
    {"label": "Fire", "icon": Icons.local_fire_department_rounded, "color": Colors.orange},
    {"label": "Rescue", "icon": Icons.health_and_safety_rounded, "color": Colors.green},
    {"label": "Food/Water", "icon": Icons.water_drop_rounded, "color": Colors.cyan},
    {"label": "Other", "icon": Icons.more_horiz_rounded, "color": Colors.grey},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(30),
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
          const SizedBox(height: 30),
          const Text("What help do you need?", style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text("Your location is being shared with nearby responders.", style: TextStyle(color: Colors.red[400], fontWeight: FontWeight.w600)),
          const SizedBox(height: 30),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.3, crossAxisSpacing: 15, mainAxisSpacing: 15),
              itemCount: helpTypes.length,
              itemBuilder: (context, index) {
                final type = helpTypes[index];
                bool isSelected = selectedHelpType == type['label'];
                return GestureDetector(
                  onTap: () => setState(() => selectedHelpType = type['label']),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected ? type['color'] : Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: isSelected ? type['color'] : const Color(0xFFE2E8F0), width: 2),
                      boxShadow: isSelected ? [BoxShadow(color: type['color'].withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))] : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(type['icon'], color: isSelected ? Colors.white : type['color'], size: 36),
                        const SizedBox(height: 10),
                        Text(type['label'], style: TextStyle(color: isSelected ? Colors.white : const Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 16)),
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
              onPressed: selectedHelpType == null ? null : () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sending $selectedHelpType request... Responders notified."), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 0),
              child: const Text("BROADCAST EMERGENCY", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }
}
