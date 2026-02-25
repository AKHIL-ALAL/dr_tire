import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String? phoneNumber;
  final String? email;
  final String displayName;
  final String emergencyContact;
  
  // Bike & Tire Details
  final String? bikeModel;
  final String? tireBrand;
  final DateTime? warrantyStart;
  final DateTime? warrantyEnd;
  final String? warrantyDocUrl;
  final DateTime createdAt;

  UserProfile({
    required this.uid,
    this.phoneNumber,
    this.email,
    required this.displayName,
    required this.emergencyContact,
    this.bikeModel,
    this.tireBrand,
    this.warrantyStart,
    this.warrantyEnd,
    this.warrantyDocUrl,
    required this.createdAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'phoneNumber': phoneNumber,
      'email': email,
      'displayName': displayName,
      'emergencyContact': emergencyContact,
      'bikeModel': bikeModel,
      'tireBrand': tireBrand,
      'warrantyStart': warrantyStart != null ? Timestamp.fromDate(warrantyStart!) : null,
      'warrantyEnd': warrantyEnd != null ? Timestamp.fromDate(warrantyEnd!) : null,
      'warrantyDocUrl': warrantyDocUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firestore Document
  factory UserProfile.fromMap(Map<String, dynamic> map, String id) {
    return UserProfile(
      uid: id,
      phoneNumber: map['phoneNumber'],
      email: map['email'],
      displayName: map['displayName'] ?? '',
      emergencyContact: map['emergencyContact'] ?? '',
      bikeModel: map['bikeModel'],
      tireBrand: map['tireBrand'],
      warrantyStart: (map['warrantyStart'] as Timestamp?)?.toDate(),
      warrantyEnd: (map['warrantyEnd'] as Timestamp?)?.toDate(),
      warrantyDocUrl: map['warrantyDocUrl'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
