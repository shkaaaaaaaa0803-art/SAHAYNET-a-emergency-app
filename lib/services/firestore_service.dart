import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/emergency_request.dart';
import '../models/app_user.dart';
import 'location_service.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final LocationService _locationService = LocationService();

  CollectionReference get _requestsCol => _db.collection('emergencyRequests');

  // ── CREATE EMERGENCY REQUEST ─────────────────────────────────────
  Future<EmergencyRequest> createRequest({
    required AppUser user,
    required String helpType,
    String severity = 'medium',
    String? notes,
  }) async {
    Position? position;
    try {
      position = await _locationService.getCurrentPosition();
    } catch (_) {
      position = null;
    }

    final lat = position?.latitude ?? 0.0;
    final lng = position?.longitude ?? 0.0;

    String? address;
    if (position != null) {
      try {
        address = await _locationService.getAddressFromCoordinates(lat, lng);
      } catch (_) {
        address = null;
      }
    }

    final request = EmergencyRequest(
      userId: user.uid,
      userName: user.name,
      type: helpType,
      status: 'pending',
      severity: severity,
      notes: notes,
      latitude: lat,
      longitude: lng,
      address: address,
      createdAt: DateTime.now(),
    );

    final docRef = await _requestsCol.add(request.toMap());
    return request.copyWith(id: docRef.id);
  }

  // ── REAL-TIME STREAM ─────────────────────────────────────────────
  Stream<List<EmergencyRequest>> userRequestsStream(String userId) {
    return _requestsCol
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => EmergencyRequest.fromDoc(doc))
        .toList());
  }

  // ── DELETE REQUEST ───────────────────────────────────────────────
  Future<void> deleteRequest(String requestId) {
    return _requestsCol.doc(requestId).delete();
  }

  // ── UPDATE USER PROFILE ──────────────────────────────────────────
  Future<void> updateUserProfile(AppUser user) async {
    await _db.collection('users').doc(user.uid).set(
      user.toMap(),
      SetOptions(merge: true),
    );
  }
}