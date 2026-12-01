import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'firestore_service.dart';

/// Loads and exposes the signed-in user's role and RBAC permission flags
/// from Cloud Firestore (`users/{uid}` -> `roles/{role}`).
class RbacService extends ChangeNotifier {
  RbacService({
    FirestoreService? firestoreService,
    FirebaseAuth? firebaseAuth,
  }) : this._internal(firestoreService, firebaseAuth);

  RbacService._internal(this._firestoreService, this._firebaseAuth);

  final FirestoreService? _firestoreService;
  final FirebaseAuth? _firebaseAuth;

  String _role = 'Staff';
  Map<String, bool> _permissions = const {};
  bool _isLoaded = false;

  String get role => _role;
  Map<String, bool> get permissions => Map.unmodifiable(_permissions);
  bool get isLoaded => _isLoaded;

  bool can(String permissionKey) {
    if (_role.toLowerCase() == 'admin' && _permissions.isEmpty) {
      return true;
    }
    return _permissions[permissionKey] ?? false;
  }

  /// Loads permissions for the currently authenticated user.
  Future<void> loadForCurrentUser() async {
    final auth = _firebaseAuth ?? FirebaseAuth.instance;
    final firestore = _firestoreService ?? FirestoreService();
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      reset();
      return;
    }

    final userDoc = await firestore.collection('users').doc(uid).get();
    final userRole = (userDoc.data()?['role'] as String?) ?? 'Staff';
    final roleDoc = await firestore
        .collection('roles')
        .doc(userRole.toLowerCase())
        .get();

    final rawPerms =
        roleDoc.data()?['permissions'] as Map<String, dynamic>? ?? const {};
    _role = userRole;
    _permissions = rawPerms.map((key, value) => MapEntry(key, value == true));
    _isLoaded = true;
    notifyListeners();
  }

  /// Sets permissions directly (useful for testing or offline seeding).
  void setPermissions({
    required String role,
    required Map<String, bool> permissions,
  }) {
    _role = role;
    _permissions = Map<String, bool>.from(permissions);
    _isLoaded = true;
    notifyListeners();
  }

  void reset() {
    _role = 'Staff';
    _permissions = const {};
    _isLoaded = false;
    notifyListeners();
  }
}
