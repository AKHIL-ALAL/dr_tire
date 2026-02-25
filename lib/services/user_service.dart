import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class UserService extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  UserProfile? _currentProfile;

  UserProfile? get currentProfile => _currentProfile;

  // Collection reference
  CollectionReference get _usersCollection => _db.collection('users_data');

  // Load User Profile
  Future<void> loadProfile(String uid) async {
    try {
      final doc = await _usersCollection.doc(uid).get().timeout(const Duration(seconds: 10));
      if (doc.exists) {
        _currentProfile = UserProfile.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error loading profile: $e");
    }
  }

  // Create or Update Profile
  Future<void> saveProfile(UserProfile profile) async {
    try {
      debugPrint("Saving profile for ${profile.uid}...");
      // Add timeout to prevent infinite loading
      await _usersCollection.doc(profile.uid).set(profile.toMap(), SetOptions(merge: true)).timeout(const Duration(seconds: 30));
      debugPrint("Profile saved successfully.");
      _currentProfile = profile;
      notifyListeners();
    } catch (e) {
      debugPrint("Error saving profile: $e");
      rethrow;
    }
  }
  
  // Upload Warranty Document (Works for Web & Mobile)
  Future<String?> uploadWarrantyDoc(String uid, Uint8List fileData, String fileName) async {
    try {
      final ref = _storage.ref().child('warranty_docs').child(uid).child(fileName);
      
      // Upload raw data (easiest for cross-platform image_picker XFile)
      final task = await ref.putData(fileData);
      return await task.ref.getDownloadURL();
    } catch (e) {
      debugPrint("Error uploading file: $e");
      // Don't block registration if upload fails, just return null
      return null;
    }
  }

  // Check if profile exists
  Future<bool> profileExists(String uid) async {
    try {
      final doc = await _usersCollection.doc(uid).get().timeout(const Duration(seconds: 30));
      return doc.exists;
    } catch (e) {
      debugPrint("Profile check fail: $e");
      return false;
    }
  }
}
