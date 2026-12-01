import '../../domain/entities/role_permission.dart';

class RolePermissionModel extends RolePermission {
  const RolePermissionModel({
    required super.id,
    required super.name,
    required super.permissions,
  });

  factory RolePermissionModel.fromMap(
    Map<String, dynamic> map, {
    String? id,
  }) {
    final rawPerms = map['permissions'] as Map<String, dynamic>? ?? const {};
    final perms = rawPerms.map((k, v) => MapEntry(k, v == true));
    return RolePermissionModel(
      id: id ?? (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      permissions: perms,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id.isNotEmpty) 'id': id,
      'name': name,
      'permissions': permissions,
    };
  }
}
