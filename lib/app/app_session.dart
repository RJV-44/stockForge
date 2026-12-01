import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AppSession extends ChangeNotifier {
  AppSession({FirebaseAuth? firebaseAuth})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  User? get currentUser => _firebaseAuth.currentUser;
  bool get isAuthenticated => currentUser != null;

  Future<void> refresh() async {
    await _firebaseAuth.currentUser?.reload();
    notifyListeners();
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    notifyListeners();
  }
}
