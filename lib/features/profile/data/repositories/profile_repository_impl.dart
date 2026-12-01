import '../../../../core/services/firestore_service.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/role_permission.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/role_permission_model.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required FirestoreService firestoreService})
    : this._(firestoreService);

  ProfileRepositoryImpl._(this._firestoreService);

  final FirestoreService _firestoreService;

  @override
  Stream<List<User>> watchUsers() {
    return _firestoreService
        .watch('users')
        .map(
          (docs) => docs
              .map(
                (d) => User(
                  id: (d['id'] ?? '').toString(),
                  name: (d['name'] ?? '').toString(),
                  email: (d['email'] ?? '').toString(),
                  role: (d['role'] ?? 'Staff').toString(),
                  avatarUrl: d['avatarUrl'] as String?,
                ),
              )
              .toList(),
        );
  }

  @override
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    String? phone,
  }) {
    return _firestoreService.update('users', uid, {
      'name': name,
      'phone': ?phone,
    });
  }

  @override
  Stream<RolePermission?> watchRolePermissions(String roleId) {
    return _firestoreService
        .collection('roles')
        .doc(roleId.toLowerCase())
        .snapshots()
        .map((doc) {
          final data = doc.data();
          if (!doc.exists || data == null) return null;
          return RolePermissionModel.fromMap(data, id: doc.id);
        });
  }

  @override
  Future<void> saveRolePermissions(RolePermission rolePermission) {
    return _firestoreService.update('roles', rolePermission.id.toLowerCase(), {
      'name': rolePermission.name,
      'permissions': rolePermission.permissions,
    });
  }

  @override
  Future<AppSettings> getSettings(String uid) async {
    final doc = await _firestoreService
        .collection('app_settings')
        .doc(uid)
        .get();
    final data = doc.data();
    if (!doc.exists || data == null) return const AppSettings();
    return AppSettings.fromMap(data);
  }

  @override
  Future<void> saveSettings(String uid, AppSettings settings) {
    return _firestoreService.create(
      'app_settings',
      settings.toMap(),
      id: uid,
    );
  }
}
