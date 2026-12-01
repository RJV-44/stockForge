import '../../../auth/domain/entities/user.dart';
import '../entities/app_settings.dart';
import '../entities/role_permission.dart';

abstract class ProfileRepository {
  Stream<List<User>> watchUsers();
  Future<void> updateUserProfile({
    required String uid,
    required String name,
    String? phone,
  });
  Stream<RolePermission?> watchRolePermissions(String roleId);
  Future<void> saveRolePermissions(RolePermission rolePermission);
  Future<AppSettings> getSettings(String uid);
  Future<void> saveSettings(String uid, AppSettings settings);
}
