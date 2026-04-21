import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              const Text(
                "Welcome to SahayNet",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              const SizedBox(height: 8),
              Text(
                "Join our community and start helping.",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 48),
              const Text(
                "Select how you want to join:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: [
                    _buildRoleCard(
                      context,
                      title: "User",
                      subtitle: "Seeking help or reporting emergencies",
                      icon: Icons.person_rounded,
                      color: Colors.blue,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegistrationForm(role: "User"))),
                    ),
                    _buildRoleCard(
                      context,
                      title: "Hospital",
                      subtitle: "Providing medical facilities & emergency care",
                      icon: Icons.local_hospital_rounded,
                      color: Colors.red,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegistrationForm(role: "Hospital"))),
                    ),
                    _buildRoleCard(
                      context,
                      title: "NGO",
                      subtitle: "Coordinating relief and support",
                      icon: Icons.groups_rounded,
                      color: Colors.green,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegistrationForm(role: "NGO"))),
                    ),
                    _buildRoleCard(
                      context,
                      title: "Volunteer",
                      subtitle: "Ready to help in your local area",
                      icon: Icons.volunteer_activism_rounded,
                      color: Colors.orange,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegistrationForm(role: "Volunteer"))),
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

  Widget _buildRoleCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withOpacity(0.2), width: 1),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600])),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey[400]),
      ),
    );
  }
}

class RegistrationForm extends StatefulWidget {
  final String role;
  const RegistrationForm({super.key, required this.role});

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};

  @override
  void dispose() {
    _controllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _saveUserData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // FIRST: Clear any existing data to ensure separation
    await prefs.clear();
    
    await prefs.setString('user_role', widget.role);
    
    // Save only fields provided during THIS login/registration session
    _controllers.forEach((key, controller) {
      prefs.setString('user_$key', controller.text);
    });
    
    // For Dashboard display
    String nameKey = widget.role == "Hospital" ? "Hospital Name" : 
                    widget.role == "NGO" ? "Organization Name" : "Full Name";
    if (_controllers.containsKey(nameKey)) {
      await prefs.setString('display_name', _controllers[nameKey]!.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Join as ${widget.role}"),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Please fill in your details",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),
              ..._buildFieldsForRole(),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      await _saveUserData();
                      if (mounted) {
                        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: const Text("Complete Registration", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFieldsForRole() {
    switch (widget.role) {
      case "User":
        return [
          _buildTextField("Full Name", Icons.person),
          _buildTextField("Email Address", Icons.email),
          _buildTextField("Phone Number", Icons.phone),
          Row(
            children: [
              Expanded(child: _buildTextField("Age", Icons.calendar_today)),
              const SizedBox(width: 16),
              Expanded(child: _buildTextField("Gender", Icons.wc)),
            ],
          ),
          _buildTextField("Emergency Contact Name", Icons.contact_emergency),
        ];
      case "Hospital":
        return [
          _buildTextField("Hospital Name", Icons.local_hospital),
          _buildTextField("Specialization (e.g., Trauma, Cardiac)", Icons.star),
          _buildTextField("Available Facilities (e.g., ICU, Ambulance)", Icons.medical_services, maxLines: 3),
          _buildTextField("Emergency Hotline", Icons.phone_forwarded),
          _buildTextField("Hospital Address", Icons.location_on),
        ];
      case "NGO":
        return [
          _buildTextField("Organization Name", Icons.corporate_fare),
          _buildTextField("Type of Support (e.g., Food, Rescue)", Icons.handshake),
          _buildTextField("Operational Areas", Icons.map),
          _buildTextField("Volunteer Count (Approx)", Icons.people),
          _buildTextField("Contact Person Name", Icons.person),
        ];
      case "Volunteer":
        return [
          _buildTextField("Full Name", Icons.person),
          _buildTextField("Skills (e.g., First Aid, Driving)", Icons.bolt),
          _buildTextField("Availability (e.g., Weekends, 24/7)", Icons.timer),
          _buildTextField("Phone Number", Icons.phone),
          _buildTextField("Current Location", Icons.my_location),
        ];
      default:
        return [];
    }
  }

  Widget _buildTextField(String label, IconData icon, {int maxLines = 1}) {
    if (!_controllers.containsKey(label)) {
      _controllers[label] = TextEditingController();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: _controllers[label],
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.red[300]),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        validator: (value) {
          if (value == null || value.isEmpty) return 'This field is required';
          return null;
        },
      ),
    );
  }
}
