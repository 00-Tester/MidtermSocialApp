// Auth service - Firebase Auth + current user profile from Firestore
// =============================================================================
// Uses lazy/safe access so the app does not crash when Firebase is not configured (e.g. web).

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/app_config.dart';
import '../models/app_user.dart';

class AuthService {
  static final AuthService _instance = AuthService._();
  factory AuthService() => _instance;

  AuthService._();

  FirebaseAuth? get _auth {
    if (!firebaseReady) return null;
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore? get _firestore {
    if (!firebaseReady) return null;
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  User? get currentFirebaseUser => _auth?.currentUser;

  Stream<User?> get authStateChanges =>
      _auth?.authStateChanges() ?? Stream.value(null);

  Future<AppUser?> getCurrentUser() async {
    final u = _auth?.currentUser;
    if (u == null || _firestore == null) return null;
    try {
      final doc = await _firestore!.collection('users').doc(u.uid).get();
      return AppUser.fromMap(u.uid, doc.data());
    } catch (_) {
      return null;
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String username,
    String displayName = '',
  }) async {
    if (_auth == null || _firestore == null) throw StateError('Firebase not ready');
    final cred = await _auth!.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = cred.user!.uid;
    final user = AppUser(
      id: uid,
      email: email,
      username: username.trim(),
      displayName: displayName.trim().isEmpty ? username.trim() : displayName.trim(),
      bio: '',
    );
    await _firestore!.collection('users').doc(uid).set(user.toMap());
  }

  Future<void> signIn(String email, String password) async {
    if (_auth == null) throw StateError('Firebase not ready');
    await _auth!.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  Future<void> updateProfile(AppUser user) async {
    if (_firestore == null) return;
    await _firestore!.collection('users').doc(user.id).update(user.toMap());
  }
}
