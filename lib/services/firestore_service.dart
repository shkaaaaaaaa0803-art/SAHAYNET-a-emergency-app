import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/emergency_request.dart';
import '../models/app_user.dart';
import 'location_service.dart';

/// Handles all Firestore operations:
/// • Creating emergency requests
/// • Real-time stream of user's requests
/// • Updating request status
/// • Live location updates during active requests
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final LocationService _locationService = LocationService();

  // Firestore collection references
  CollectionReference get _requestsCol => _db.collection('emergencyRequests');
  CollectionReference get _usersCol    => _db.collection('users');

  // ─────────────────────────────────────────────────────────────────
  // CREATE EMERGENCY REQUEST
  // Fetches current location, reverse geocodes it, then saves to Firestore.
  // Returns the created request with its Firestore document ID.
  // ─────────────────────────────────────────────────────────────────
  Future<EmergencyRequest> createRequest({
    required AppUser user,
    required String helpType,
  }) async {
    // 1. Get current GPS position
    final position = await _locationService.getCurrentPosition();

    final lat = position?.latitude ?? 0.0;
    final lng = position?.longitude ?? 0.0;

    // 2. Reverse geocode to get a readable address
    String? address;
    if (position != null) {
      address = await _locationService.getAddressFromCoordinates(lat, lng);
    }

    // 3. Build the request object
    final request = EmergencyRequest(
      userId: user.uid,
      userName: user.name,
      type: helpType,
      status: 'pending',
      latitude: lat,
      longitude: lng,
      address: address,
      createdAt: DateTime.now(),
    );

    // 4. Save to Firestore
    final docRef = await _requestsCol.add(request.toMap());

    return request.copyWith(id: docRef.id);
  }

  // ─────────────────────────────────────────────────────────────────
  // REAL-TIME STREAM of requests for a specific user
  // Use this in a StreamBuilder on the history/dashboard screen.
  // ─────────────────────────────────────────────────────────────────
  Stream<List<EmergencyRequest>> userRequestsStream(String userId) {
    return _requestsCol
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => EmergencyRequest.fromDoc(doc))
        .toList());
  }

  // ─────────────────────────────────────────────────────────────────
  // GET ALL REQUESTS (for admin panel)
  // ─────────────────────────────────────────────────────────────────
  Stream<List<EmergencyRequest>> allRequestsStream() {
    return _requestsCol
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => EmergencyRequest.fromDoc(doc))
        .toList());
  }

  // ─────────────────────────────────────────────────────────────────
  // UPDATE REQUEST STATUS
  // status: "pending" | "dispatched" | "resolved"
  // ─────────────────────────────────────────────────────────────────
  Future<void> updateStatus(String requestId, String status) {
    return _requestsCol.doc(requestId).update({'status': status});
  }

  // ─────────────────────────────────────────────────────────────────
  // UPDATE LIVE LOCATION on an active request
  // Call this inside a location stream subscription.
  // ─────────────────────────────────────────────────────────────────
  Future<void> updateLocation({
    required String requestId,
    required double lat,
    required double lng,
  }) {
    return _requestsCol.doc(requestId).update({
      'latitude': lat,
      'longitude': lng,
      'locationUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ─────────────────────────────────────────────────────────────────
  // DELETE REQUEST (cancel before dispatch)
  // ─────────────────────────────────────────────────────────────────
  Future<void> deleteRequest(String requestId) {
    return _requestsCol.doc(requestId).delete();
  }

  // ─────────────────────────────────────────────────────────────────
  // SAVE / UPDATE USER PROFILE
  // ─────────────────────────────────────────────────────────────────
  Future<void> saveUser(AppUser user) {
    return _usersCol.doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }
}