import 'package:flutter/material.dart';
import '../services/auth_service.dart';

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
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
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
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegistrationForm(role: "User"),
                        ),
                      ),
                    ),
                    _buildRoleCard(
                      context,
                      title: "Hospital",
                      subtitle: "Providing medical facilities & emergency care",
                      icon: Icons.local_hospital_rounded,
                      color: Colors.red,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const RegistrationForm(role: "Hospital"),
                        ),
                      ),
                    ),
                    _buildRoleCard(
                      context,
                      title: "NGO",
                      subtitle: "Coordinating relief and support",
                      icon: Icons.groups_rounded,
                      color: Colors.green,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegistrationForm(role: "NGO"),
                        ),
                      ),
                    ),
                    _buildRoleCard(
                      context,
                      title: "Volunteer",
                      subtitle: "Ready to help in your local area",
                      icon: Icons.volunteer_activism_rounded,
                      color: Colors.orange,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const RegistrationForm(role: "Volunteer"),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Already have account
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignInScreen(),
                          ),
                        ),
                        child: const Text(
                          "Already have an account? Sign In",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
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

  Widget _buildRoleCard(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required Color color,
        required VoidCallback onTap,
      }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withOpacity(0.2), width: 1),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: Icon(Icons.arrow_forward_ios_rounded,
            size: 16, color: Colors.grey[400]),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// SIGN IN SCREEN
// ─────────────────────────────────────────────
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _authService = AuthService();
  bool _loading = false;
  String? _error;

  Future<void> _login() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await _authService.login(
        email: _emailCtrl.text,
        password: _passCtrl.text,
      );
      if (result != null && mounted) {
        Navigator.pushNamedAndRemoveUntil(
            context, '/dashboard', (route) => false);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sign In"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),
            TextField(
              controller: _emailCtrl,
              decoration: _inputDecoration("Email", Icons.email),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: _inputDecoration("Password", Icons.lock),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _loading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Sign In",
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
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
    );
  }
}

// ─────────────────────────────────────────────
// REGISTRATION FORM
// ─────────────────────────────────────────────
class RegistrationForm extends StatefulWidget {
  final String role;
  const RegistrationForm({super.key, required this.role});

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _ctrl = {};
  final _authService = AuthService();
  bool _loading = false;
  String? _error;

  TextEditingController _c(String key) {
    _ctrl[key] ??= TextEditingController();
    return _ctrl[key]!;
  }

  @override
  void dispose() {
    _ctrl.forEach((_, c) => c.dispose());
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      switch (widget.role) {
        case "User":
          await _authService.registerUser(
            fullName: _c("Full Name").text,
            email: _c("Email").text,
            password: _c("Password").text,
            phone: _c("Phone").text,
            bloodGroup: _c("Blood Group").text,
            city: _c("City").text,
            state: _c("State").text,
          );
          break;

        case "Hospital":
          await _authService.registerHospital(
            hospitalName: _c("Hospital Name").text,
            email: _c("Email").text,
            password: _c("Password").text,
            phone: _c("Phone").text,
            registrationNumber: _c("Registration Number").text,
            hospitalType: _c("Hospital Type").text,
            city: _c("City").text,
            state: _c("State").text,
            emergencyPhone: _c("Emergency Phone").text,
          );
          break;

        case "NGO":
          await _authService.registerNGO(
            ngoName: _c("NGO Name").text,
            email: _c("Email").text,
            password: _c("Password").text,
            phone: _c("Phone").text,
            registrationNumber: _c("Registration Number").text,
            registrationType: _c("Registration Type").text,
            contactPersonName: _c("Contact Person Name").text,
            city: _c("City").text,
            state: _c("State").text,
            description: _c("Description").text,
          );
          break;

        case "Volunteer":
          await _authService.registerVolunteer(
            fullName: _c("Full Name").text,
            email: _c("Email").text,
            password: _c("Password").text,
            phone: _c("Phone").text,
            city: _c("City").text,
            state: _c("State").text,
            bloodGroup: _c("Blood Group").text,
          );
          break;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Registration successful! 🎉"),
            backgroundColor: Colors.green,
          ),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
              context, '/dashboard', (route) => false);
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Join as ${widget.role}"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Fill in your details",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),
              ..._fieldsForRole(),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _loading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Complete Registration",
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _fieldsForRole() {
    // Common fields for all roles
    final common = [
      _field("Email", Icons.email, keyboardType: TextInputType.emailAddress),
      _field("Password", Icons.lock, obscure: true),
      _field("Phone", Icons.phone, keyboardType: TextInputType.phone),
      _field("City", Icons.location_city),
      _field("State", Icons.map),
    ];

    switch (widget.role) {
      case "User":
        return [
          _field("Full Name", Icons.person),
          ...common,
          _field("Blood Group", Icons.bloodtype),
        ];
      case "Hospital":
        return [
          _field("Hospital Name", Icons.local_hospital),
          ...common,
          _field("Registration Number", Icons.numbers),
          _field("Hospital Type", Icons.category),
          _field("Emergency Phone", Icons.phone_forwarded),
        ];
      case "NGO":
        return [
          _field("NGO Name", Icons.corporate_fare),
          ...common,
          _field("Registration Number", Icons.numbers),
          _field("Registration Type", Icons.category),
          _field("Contact Person Name", Icons.person),
          _field("Description", Icons.description, maxLines: 3),
        ];
      case "Volunteer":
        return [
          _field("Full Name", Icons.person),
          ...common,
          _field("Blood Group", Icons.bloodtype),
          _field("Skills (comma separated)", Icons.bolt),
        ];
      default:
        return [];
    }
  }

  Widget _field(
      String label,
      IconData icon, {
        int maxLines = 1,
        bool obscure = false,
        TextInputType keyboardType = TextInputType.text,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: _c(label),
        maxLines: maxLines,
        obscureText: obscure,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.red[300]),
          border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
        validator: (v) =>
        (v == null || v.isEmpty) ? 'This field is required' : null,
      ),
    );
  }
}
