import 'package:cloud_firestore/cloud_firestore.dart';

class EmergencyRequest {
  final String? id;
  final String userId;
  final String userName;
  final String type;
  final String status;
  final String severity; // Added field
  final String? notes;
  final double latitude;
  final double longitude;
  final String? address;
  final DateTime createdAt;

  EmergencyRequest({
    this.id,
    required this.userId,
    required this.userName,
    required this.type,
    required this.status,
    required this.severity,
    this.notes,
    required this.latitude,
    required this.longitude,
    this.address,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'type': type,
      'status': status,
      'severity': severity,
      'notes': notes,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'createdAt': createdAt,
    };
  }

  factory EmergencyRequest.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EmergencyRequest(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      type: data['type'] ?? '',
      status: data['status'] ?? '',
      severity: data['severity'] ?? 'Medium',
      notes: data['notes'],
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      address: data['address'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  EmergencyRequest copyWith({
    String? id,
    String? userId,
    String? userName,
    String? type,
    String? status,
    String? severity,
    String? notes,
    double? latitude,
    double? longitude,
    String? address,
    DateTime? createdAt,
  }) {
    return EmergencyRequest(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      type: type ?? this.type,
      status: status ?? this.status,
      severity: severity ?? this.severity,
      notes: notes ?? this.notes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
