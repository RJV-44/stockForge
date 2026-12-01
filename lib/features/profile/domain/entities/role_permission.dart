class RolePermission {
  final String id;
  final String name;
  final Map<String, bool> permissions;

  const RolePermission({
    required this.id,
    required this.name,
    required this.permissions,
  });

  bool can(String key) => permissions[key] ?? false;
}
