import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── REGISTER USER ────────────────────────────────────────────────
  Future<void> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    String bloodGroup = '',
    String city = '',
    String state = '',
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await cred.user!.updateDisplayName(fullName.trim());
      await _db.collection('users').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'fullName': fullName.trim(),
        'name': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'bloodGroup': bloodGroup,
        'address': {'city': city, 'state': state},
        'role': 'user',
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  // ── REGISTER HOSPITAL ────────────────────────────────────────────
  Future<void> registerHospital({
    required String hospitalName,
    required String email,
    required String password,
    required String phone,
    required String registrationNumber,
    required String hospitalType,
    required String city,
    required String state,
    String emergencyPhone = '',
    List<String> specializations = const [],
    bool hasICU = false,
    bool hasBloodBank = false,
    bool hasAmbulance = false,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await _db.collection('hospitals').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'hospitalName': hospitalName.trim(),
        'name': hospitalName.trim(),
        'fullName': hospitalName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'emergencyPhone': emergencyPhone,
        'registrationNumber': registrationNumber.trim(),
        'hospitalType': hospitalType,
        'address': {'city': city, 'state': state},
        'specializations': specializations,
        'hasICU': hasICU,
        'hasBloodBank': hasBloodBank,
        'hasAmbulance': hasAmbulance,
        'role': 'hospital',
        'isVerified': false,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  // ── REGISTER NGO ─────────────────────────────────────────────────
  Future<void> registerNGO({
    required String ngoName,
    required String email,
    required String password,
    required String phone,
    required String registrationNumber,
    required String registrationType,
    required String contactPersonName,
    required String city,
    required String state,
    String description = '',
    List<String> focusAreas = const [],
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await _db.collection('ngos').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'ngoName': ngoName.trim(),
        'name': ngoName.trim(),
        'fullName': ngoName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'registrationNumber': registrationNumber.trim(),
        'registrationType': registrationType,
        'description': description,
        'focusAreas': focusAreas,
        'address': {'city': city, 'state': state},
        'contactPerson': {'name': contactPersonName},
        'role': 'ngo',
        'isVerified': false,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  // ── REGISTER VOLUNTEER ───────────────────────────────────────────
  Future<void> registerVolunteer({
    required String fullName,
    required String email,
    required String password,
    required String phone,
    required String city,
    required String state,
    String bloodGroup = '',
    bool isBloodDonor = false,
    List<String> skills = const [],
    List<String> languages = const [],
    bool availableWeekends = false,
    bool availableWeekdays = false,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      await cred.user!.updateDisplayName(fullName.trim());
      await _db.collection('volunteers').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'fullName': fullName.trim(),
        'name': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'bloodGroup': bloodGroup,
        'isBloodDonor': isBloodDonor,
        'skills': skills,
        'languages': languages,
        'availability': {
          'weekdays': availableWeekdays,
          'weekends': availableWeekends,
        },
        'address': {'city': city, 'state': state},
        'role': 'volunteer',
        'isVerified': false,
        'isAvailableNow': false,
        'tasksCompleted': 0,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  // ── LOGIN ────────────────────────────────────────────────────────
  Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final uid = cred.user!.uid;
      for (final collection in ['users', 'hospitals', 'ngos', 'volunteers']) {
        final doc = await _db.collection(collection).doc(uid).get();
        if (doc.exists) {
          return {'role': doc['role'], 'data': doc.data()};
        }
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  // ── GET USER ─────────────────────────────────────────────────────
  Future<AppUser?> getUser(String uid) async {
    for (final collection in ['users', 'hospitals', 'ngos', 'volunteers']) {
      final doc = await _db.collection(collection).doc(uid).get();
      if (doc.exists) return AppUser.fromDoc(doc);
    }
    return null;
  }

  // ── LOGOUT ───────────────────────────────────────────────────────
  Future<void> logout() => _auth.signOut();

  // ── FORGOT PASSWORD ──────────────────────────────────────────────
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapAuthError(e.code);
    }
  }

  // ── Error Mapping ────────────────────────────────────────────────
  String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}