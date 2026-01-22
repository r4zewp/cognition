
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth;

  AuthRepository({FirebaseAuth? firebaseAuth}) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  Stream<UserModel?> get user => _firebaseAuth.authStateChanges().map((firebaseUser) {
        if (firebaseUser == null) {
          return null;
        } else {
          return UserModel(uid: firebaseUser.uid);
        }
      });

  Future<UserModel?> signInAnonymouslyIfNeeded() async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      try {
        final userCredential = await _firebaseAuth.signInAnonymously();
        final user = userCredential.user;
        if (user != null) {
          return UserModel(uid: user.uid);
        } else {
          return null;
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error signing in anonymously: $e');
        }
        return null;
      }
    } else {
      return UserModel(uid: currentUser.uid);
    }
  }
}
