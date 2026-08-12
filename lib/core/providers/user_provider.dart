import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _username = 'Traveller';
  String _bio = '';
  String? _profileImagePath;
  String? _profileImageUrl;
  int _followerCount = 0;
  int _followingCount = 0;
  int _postsCount = 0;
  bool _isLoading = true;

  String get username => _username;
  String get bio => _bio;
  String? get profileImagePath => _profileImagePath;
  String? get profileImageUrl => _profileImageUrl;
  int get followerCount => _followerCount;
  int get followingCount => _followingCount;
  int get postsCount => _postsCount;
  bool get isLoading => _isLoading;

  UserProvider() {
    loadUserData();
  }

  Future<void> loadUserData() async {
    _isLoading = true;
    notifyListeners();

    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      final data = doc.data();

      _username = (data?['username'] as String?) ??
          _auth.currentUser?.displayName ??
          _auth.currentUser?.email ??
          'Traveller';
      _bio = (data?['bio'] as String?) ?? '';
      _followerCount = (data?['followerCount'] as int?) ?? 0;
      _followingCount = (data?['followingCount'] as int?) ?? 0;
      _postsCount = (data?['postsCount'] as int?) ?? 0;
      _profileImageUrl = data?['profileImageUrl'] as String?;

      // Load local image fallback
      final prefs = await SharedPreferences.getInstance();
      _profileImagePath = prefs.getString('profileImagePath');

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _username = _auth.currentUser?.displayName ??
          _auth.currentUser?.email ??
          'Traveller';
      _isLoading = false;
      notifyListeners();
    }
  }

  void refresh() {
    loadUserData();
  }
}
